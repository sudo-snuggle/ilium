{ ... }:

{
  hardware.uinput.enable = true;

  services.kanata = {
    enable = true;
    keyboards = {
      internalKeyboard = {
        devices = [ ]; # grabs all keyboards; narrow to /dev/input/by-path/*-event-kbd later if needed
        extraDefCfg = ''
          process-unmapped-keys yes
          concurrent-tap-hold yes
        '';
        config = ''
          (defvirtualkeys
            v_lalt lalt
            v_lctl lctl
          )

          (defsrc
            lctl lalt tab j k ralt pgup pgdn
          )

          (defalias
            swap_lalt (multi
              lctl
              (layer-while-held held_lalt)
              (on-release release-vkey v_lalt)
            )

            swap_lctl (multi
              lalt
              (layer-while-held held_lctl)
              (on-release release-vkey v_lctl)
            )

            alt_tab (fork
              (multi lalt (on-press press-vkey v_lalt) (release-key lctl) tab)
              tab
              (lalt)
            )

            ctrl_tab (fork
              (multi lctl (on-press press-vkey v_lctl) (release-key lalt) tab)
              tab
              (lctl)
            )

            play_pause pp
            prev_track prev
            next_track next
          )

          (deflayer base
            @swap_lctl @swap_lalt tab j k @play_pause @prev_track @next_track
          )

          (deflayer held_lalt
            _          _          @alt_tab j k @play_pause @prev_track @next_track
          )

          (deflayer held_lctl
            _          _          @ctrl_tab j k @play_pause @prev_track @next_track
          )

          (defchordsv2
            (j k) esc 50 first-release ()
          )
        '';
      };
    };
  };
}
