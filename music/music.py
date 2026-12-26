#!/usr/bin/env python3
"""
1. Delete folders with "album" in their name in ~/Downloads/metube/
2. Move ~/Downloads/metube/<user>/ audio into ~/Music/<user>/<Artist>/<Album>/
3. Tag each new album: primary artist, album, title, genres, release year

Run: python3 music.py
"""

from __future__ import annotations

import datetime
import json
import os
import re
import shlex
import shutil
import sys
import time
from pathlib import Path
from typing import Any

try:
    import requests
    from mutagen import File as MutagenFile
    from mutagen.id3 import TALB, TCON, TDRC, TIT2, TPE1
    from mutagen.mp3 import MP3
    from mutagen.mp4 import MP4
except ImportError:
    # Restart inside nix-shell, which provides the two libraries
    if os.environ.get("MUSIC_PY_NIX"):
        raise
    os.environ["MUSIC_PY_NIX"] = "1"
    os.execvp("nix-shell", [
        "nix-shell", "-p", "python3.withPackages (p: [ p.mutagen p.requests ])",
        "--run", shlex.join(["python3", os.path.abspath(__file__), *sys.argv[1:]]),
    ])

HOME = Path.home()
METUBE_ROOT = HOME / "Downloads" / "metube"
MUSIC_ROOT = HOME / "Music"

LASTFM_API_KEY = "956a19b94112e184f4dca4a0dd015980"
USER_AGENT = "HermesMusicOrganizer/4.0 (local-homelab@example.invalid)"

AUDIO_EXTS = {".opus", ".m4a", ".mp3", ".flac", ".ogg", ".wav", ".aac", ".wma"}
MANIFEST = ".enrich_manifest.json"
DONE_MARKER = "script .txt"

JUNK_GENRES = {
    "music", "bonus track", "bonus tracks", "seen live", "favorites", "favourite",
    "favourites", "albums i own", "under 2000 listeners", "spotify", "youtube",
    "apple music", "remastered", "explicit", "clean", "album", "single", "ep",
    "soundtrack", "live", "instrumental", "acoustic", "karaoke", "all", "other", "pop/rock",
}


# ---------- helpers ----------

def primary_artist(raw: str | None) -> str:
    return (raw or "").split(",", 1)[0].strip() or "Unknown Artist"


def safe_name(name: str, fallback: str) -> str:
    cleaned = re.sub(r'[\\/:*?"<>|]+', "_", (name or "").strip())
    return re.sub(r"\s+", " ", cleaned).strip(" .") or fallback


def clean_genres(raw: list[str], artist: str, album: str) -> list[str]:
    blocked = {artist.lower().strip(), album.lower().strip(), *JUNK_GENRES}
    result: list[str] = []
    seen: set[str] = set()
    for genre in raw:
        for part in re.split(r"[,;/|]+", genre):
            item = re.sub(r"\s+", " ", part).strip()
            low = item.lower()
            if not 2 <= len(item) <= 35 or item.isdigit() or low in blocked or low in seen:
                continue
            if any(w in low for w in ("2000 listeners", "seen live", "favorites", "remaster")):
                continue
            seen.add(low)
            result.append(item.title() if item.islower() else item)
    return result[:3]


def get_json(url: str, **params: Any) -> dict:
    try:
        r = requests.get(url, params=params or None, timeout=15,
                         headers={"User-Agent": USER_AGENT, "Accept": "application/json"})
        return r.json() if r.status_code == 200 else {}
    except (requests.RequestException, ValueError):
        return {}


# ---------- step 1: organize ----------

def read_metadata(path: Path) -> dict[str, str]:
    tags: Any = {}
    try:
        audio = MutagenFile(path, easy=True)
        tags = (audio.tags if audio is not None else None) or {}
    except Exception as exc:
        print(f"  [WARN] Could not read tags from {path.name}: {exc}")

    def first(*keys: str) -> str | None:
        for key in keys:
            try:
                value = tags.get(key)
            except (KeyError, ValueError):
                continue
            if isinstance(value, (list, tuple)):
                value = value[0] if value else None
            if value and str(value).strip():
                return str(value).strip()
        return None

    title = first("title") or path.stem
    return {
        "artist": primary_artist(first("artist", "albumartist", "performer")),
        "album": first("album") or title,
        "title": title,
    }


def organize(user_dir: Path) -> None:
    print(f"\n=== Organizing: {user_dir.name} ===")
    manifests: dict[Path, list[dict[str, str]]] = {}

    for audio in sorted(p for p in user_dir.rglob("*") if p.suffix.lower() in AUDIO_EXTS):
        meta = read_metadata(audio)
        album_dir = (MUSIC_ROOT / user_dir.name
                     / safe_name(meta["artist"], "Unknown Artist")
                     / safe_name(meta["album"], "Unknown Album"))
        album_dir.mkdir(parents=True, exist_ok=True)

        shutil.move(str(audio), str(album_dir / audio.name))
        manifests.setdefault(album_dir, []).append({"file": audio.name, **meta})
        print(f"  Moved: {audio.name} -> {album_dir.relative_to(MUSIC_ROOT)}/")

    for album_dir, new_tracks in manifests.items():
        tracks = {t["file"]: t for t in load_tracks(album_dir)}
        tracks.update({t["file"]: t for t in new_tracks})
        (album_dir / MANIFEST).write_text(
            json.dumps({"tracks": list(tracks.values())}, indent=2, ensure_ascii=False),
            encoding="utf-8")
        (album_dir / DONE_MARKER).unlink(missing_ok=True)  # re-tag with the new tracks

    for root, _, _ in os.walk(user_dir, topdown=False):
        path = Path(root)
        if path != user_dir and not any(path.iterdir()):
            path.rmdir()


def load_tracks(album_dir: Path) -> list[dict[str, str]]:
    try:
        return json.loads((album_dir / MANIFEST).read_text(encoding="utf-8"))["tracks"]
    except (OSError, ValueError, KeyError):
        return []


# ---------- step 2: genres, year and tags ----------

def lookup(artist: str, album: str) -> tuple[list[str], str | None]:
    genres: list[str] = []
    dates: list[str] = []

    # MusicBrainz
    groups = get_json("https://musicbrainz.org/ws/2/release-group/",
                      query=f'releasegroup:"{album}" AND artist:"{artist}"',
                      fmt="json", limit=5).get("release-groups") or []
    time.sleep(1.1)
    dates += [g.get("first-release-date") or "" for g in groups]
    if groups:
        genres += [g["name"] for g in groups[0].get("genres") or []]
        tags = sorted(groups[0].get("tags") or [], key=lambda t: t.get("count", 0), reverse=True)
        genres += [t["name"] for t in tags[:6]]

    # iTunes
    for item in get_json("https://itunes.apple.com/search", term=f"{artist} {album}",
                         media="music", entity="album", limit=5).get("results") or []:
        found = str(item.get("artistName") or "").lower()
        if artist.lower() in found or found in artist.lower():
            dates.append(item.get("releaseDate") or "")
            genres.append(item.get("primaryGenreName") or "")
            break

    # Deezer
    hits = get_json("https://api.deezer.com/search/album",
                    q=f'artist:"{artist}" album:"{album}"', limit=1).get("data") or []
    if hits:
        detail = get_json(f"https://api.deezer.com/album/{hits[0]['id']}")
        dates.append(detail.get("release_date") or "")
        genres += [g["name"] for g in (detail.get("genres") or {}).get("data") or []]

    # Last.fm
    info = get_json("https://ws.audioscrobbler.com/2.0/", method="album.getinfo",
                    api_key=LASTFM_API_KEY, artist=artist, album=album, format="json")
    tags = ((info.get("album") or {}).get("tags") or {})
    tags = tags.get("tag", []) if isinstance(tags, dict) else []
    tags = [tags] if isinstance(tags, dict) else tags
    genres += [t.get("name") or "" for t in tags]

    this_year = datetime.date.today().year
    years = [int(d[:4]) for d in dates if d[:4].isdigit() and 1900 <= int(d[:4]) <= this_year]
    return clean_genres(genres, artist, album), str(min(years)) if years else None


def write_tags(path: Path, meta: dict[str, str], genres: list[str], year: str | None) -> None:
    values = {"artist": [meta["artist"]], "album": [meta["album"]], "title": [meta["title"]]}
    if genres:
        values["genre"] = genres
    if year:
        values["date"] = [year]

    try:
        audio = MutagenFile(path)
        if audio is None:
            return
        if audio.tags is None:
            audio.add_tags()
        if isinstance(audio, MP3):
            frames = {"artist": TPE1, "album": TALB, "title": TIT2, "genre": TCON, "date": TDRC}
            for key, value in values.items():
                audio.tags.setall(frames[key].__name__, [frames[key](encoding=3, text=value)])
        elif isinstance(audio, MP4):
            keys = {"artist": "\xa9ART", "album": "\xa9alb", "title": "\xa9nam",
                    "genre": "\xa9gen", "date": "\xa9day"}
            for key, value in values.items():
                audio.tags[keys[key]] = [", ".join(value)]
        else:  # Opus, Ogg, FLAC
            for key, value in values.items():
                audio.tags[key] = value
        audio.save()
    except Exception as exc:
        print(f"    [WARN] Could not tag {path.name}: {exc}")


def enrich(album_dir: Path) -> None:
    if (album_dir / DONE_MARKER).exists():
        return
    files = sorted(p for p in album_dir.iterdir()
                   if p.is_file() and p.suffix.lower() in AUDIO_EXTS)
    if not files:
        return

    known = {t["file"]: t for t in load_tracks(album_dir)}
    first = next(iter(known.values()), {})
    artist = primary_artist(first.get("artist") or album_dir.parent.name)
    album = first.get("album") or album_dir.name

    print(f"  Album: {artist} - {album} ({len(files)} track(s))")
    genres, year = lookup(artist, album)
    print(f"    Genres={genres or 'N/A'} | Year={year or 'N/A'}")

    for path in files:
        entry = known.get(path.name, {})
        meta = {
            "artist": primary_artist(entry.get("artist") or artist),
            "album": entry.get("album") or album,
            "title": entry.get("title") or read_metadata(path)["title"],
        }
        write_tags(path, meta, genres, year)

    (album_dir / DONE_MARKER).write_text("processed\n", encoding="utf-8")


# ---------- main ----------

def subdirs(path: Path) -> list[Path]:
    if not path.is_dir():
        return []
    return sorted(p for p in path.iterdir() if p.is_dir() and not p.name.startswith("."))


def main() -> None:
    for folder in subdirs(METUBE_ROOT):
        if "album" in folder.name.lower():
            shutil.rmtree(folder)
            print(f"Deleted: {folder.name}/")
        else:
            organize(folder)

    for user_dir in subdirs(MUSIC_ROOT):
        print(f"\n=== Tagging: {user_dir.name} ===")
        for artist_dir in subdirs(user_dir):
            for album_dir in subdirs(artist_dir):
                enrich(album_dir)

    print("\nDone.")


if __name__ == "__main__":
    main()