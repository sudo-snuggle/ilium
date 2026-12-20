#!/usr/bin/env bash
set -euo pipefail

FLAKE_DIR="$HOME/ilium"

# 1. Target SSH (defaults to yasiru@nixos)
read -rp "Enter target SSH [yasiru@nixos]: " TARGET
TARGET="${TARGET:-yasiru@nixos}"

echo ""
echo "=== Connecting to ${TARGET} ==="
ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=accept-new "$TARGET" "echo 'Connected to \$(hostname)!'"

# 2. List available flakes in your local ~/ilium repo
echo ""
echo "=== Available hosts in ${FLAKE_DIR} ==="
HOSTS=$(nix eval --raw \
    "${FLAKE_DIR}#nixosConfigurations" \
    --apply 'x: builtins.concatStringsSep "\n" (builtins.attrNames x)')

mapfile -t HOST_ARR <<< "$HOSTS"
for i in "${!HOST_ARR[@]}"; do
    echo "  $((i + 1))) ${HOST_ARR[$i]}"
done
echo ""

read -rp "Pick a host number or type the host name: " CHOICE
if [[ "$CHOICE" =~ ^[0-9]+$ ]] && (( CHOICE >= 1 && CHOICE <= ${#HOST_ARR[@]} )); then
    HOST="${HOST_ARR[$((CHOICE - 1))]}"
else
    HOST="$CHOICE"
fi

TARGET_HW="${FLAKE_DIR}/myrmidons/${HOST}/hardware-configuration.nix"

# 3. Copy hardware-configuration.nix from server over SSH
echo ""
if [[ -f "$TARGET_HW" ]]; then
    read -rp "${TARGET_HW} already exists. Replace it? (y/N): " REPLACE
    if [[ "$REPLACE" =~ ^[Yy]$ ]]; then
        scp -o StrictHostKeyChecking=accept-new "${TARGET}:/etc/nixos/hardware-configuration.nix" "$TARGET_HW"
        echo "Replaced ${TARGET_HW}"
    else
        echo "Keeping existing ${TARGET_HW}"
    fi
else
    mkdir -p "$(dirname "$TARGET_HW")"
    scp -o StrictHostKeyChecking=accept-new "${TARGET}:/etc/nixos/hardware-configuration.nix" "$TARGET_HW"
    echo "Saved ${TARGET_HW}"
fi

# Stage it so Nix flakes sees the new/updated file
git -C "$FLAKE_DIR" add "myrmidons/${HOST}/hardware-configuration.nix"

# 4. Deploy the flake to the remote server over SSH
echo ""
read -rp "Deploy ${FLAKE_DIR}#${HOST} to ${TARGET}? Type 'YES' to continue: " CONFIRM
[[ "$CONFIRM" == "YES" ]] || { echo "Aborted."; exit 1; }

echo "=== Deploying ${HOST} to ${TARGET} ==="
nixos-rebuild switch \
    --flake "${FLAKE_DIR}#${HOST}" \
    --target-host "$TARGET" \
    --use-remote-sudo

echo ""
echo "=== Done! ${HOST} is now running your flake. ==="