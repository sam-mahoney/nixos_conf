{
  config,
  pkgs,
  lib,
  theme,
  osConfig,
  ...
}:

let
  p = theme.palette;
  wallpaper = import ../wallpaper.nix { inherit pkgs lib theme; };
in
{
  wayland.windowManager.sway = {
    enable = true;
    # Same SwayFX build as the system (modules/nixos/desktop.nix); this one wins on PATH
    package = osConfig.programs.sway.package;
    # SwayFX's --validate needs a GPU for its renderer, which the build sandbox lacks.
    # Check by hand instead: sway --validate --config ~/.config/sway/config
    checkConfig = false;
    config = rec {
      modifier = "Mod1"; # Alt key
      terminal = "ghostty";
      defaultWorkspace = "workspace number 1";

      fonts = {
        names = [ theme.fonts.mono ];
        size = 11.0;
      };

      # Sway adds outer on top of inner at screen edges, so subtract to match AeroSpace
      gaps = {
        inner = theme.gaps.inner;
        outer = theme.gaps.outer - theme.gaps.inner;
        # No gaps when a workspace shows a single window
        smartGaps = true;
      };

      window = {
        titlebar = false;
        border = 2;
        commands = [
          { criteria = { app_id = "pavucontrol"; }; command = "floating enable"; }
          { criteria = { app_id = "nm-connection-editor"; }; command = "floating enable"; }
          { criteria = { app_id = "blueman-manager"; }; command = "floating enable"; }
          { criteria = { window_role = "pop-up"; }; command = "floating enable"; }
          { criteria = { window_role = "dialog"; }; command = "floating enable"; }
          { criteria = { window_type = "dialog"; }; command = "floating enable"; }
        ];
      };
      floating = { titlebar = false; border = 2; };

      colors = {
        focused = {
          border = p.blue; background = p.black; text = p.fg;
          indicator = p.blue; childBorder = p.blue;
        };
        focusedInactive = {
          border = p.gray3; background = p.black; text = p.gray1;
          indicator = p.gray3; childBorder = p.gray3;
        };
        unfocused = {
          border = p.gray5; background = p.black; text = p.gray3;
          indicator = p.gray5; childBorder = p.gray5;
        };
        urgent = {
          border = p.red; background = p.black; text = p.fg;
          indicator = p.red; childBorder = p.red;
        };
      };

      output."*".bg =
        if wallpaper != null then "${wallpaper} fill" else "${p.black} solid_color";

      input = {
        "type:keyboard" = {
          xkb_layout = "us";
          xkb_options = "caps:escape";
          repeat_delay = "300";
          repeat_rate = "50";
        };
        "type:touchpad" = {
          tap = "enabled";
          natural_scroll = "enabled";
          dwt = "enabled";
          middle_emulation = "enabled";
        };
        "type:pointer" = {
          natural_scroll = "enabled";
        };
      };

      startup = [
        { command = "noctalia --daemon"; }
        { command = "nm-applet --indicator"; }
        { command = "blueman-applet"; }
        # A sway reload (every rebuild that changes this config) resets outputs to
        # defaults, so make kanshi re-apply its profile. Fails harmlessly at login,
        # before kanshi is up.
        {
          command = "${config.services.kanshi.package}/bin/kanshictl reload";
          always = true;
        }
      ];

      assigns = {
        "9" = [
          { class = "Slack"; }
          { app_id = "Slack"; }
        ];
      };

      focus = { followMouse = true; wrapping = "yes"; };
      bars = [ ];

      keybindings =
        let mod = modifier;
        in {
          # Launchers
          "${mod}+Return" = "exec ${terminal}";
          # Plain shell without herdr (see ghostty.nix)
          "${mod}+Shift+Return" = "exec ${terminal} --config-file=${config.xdg.configHome}/ghostty/plain";
          "${mod}+Shift+b" = "exec firefox";
          "${mod}+d" = "exec noctalia msg panel-toggle launcher";

          # Window management
          "${mod}+q" = "kill";
          "${mod}+Shift+e" = "exec swaynag -t warning -m 'Exit Sway?' -B 'Yes' 'swaymsg exit'";
          "${mod}+Shift+c" = "reload";

          # Focus (vim-style)
          "${mod}+h" = "focus left";
          "${mod}+j" = "focus down";
          "${mod}+k" = "focus up";
          "${mod}+l" = "focus right";

          # Move windows
          "${mod}+Shift+h" = "move left";
          "${mod}+Shift+j" = "move down";
          "${mod}+Shift+k" = "move up";
          "${mod}+Shift+l" = "move right";

          # Layout
          "${mod}+slash" = "layout toggle splitv splith";
          "${mod}+comma" = "layout toggle tabbed stacking";
          "${mod}+f" = "fullscreen toggle";
          "${mod}+Shift+f" = "floating toggle";
          "${mod}+space" = "focus mode_toggle";
          "${mod}+b" = "splith";
          "${mod}+v" = "splitv";

          # Resize
          "${mod}+minus" = "resize shrink width 50 px";
          "${mod}+equal" = "resize grow width 50 px";
          "${mod}+Shift+minus" = "resize shrink height 50 px";
          "${mod}+Shift+equal" = "resize grow height 50 px";

          # Workspaces
          "${mod}+1" = "workspace number 1";
          "${mod}+2" = "workspace number 2";
          "${mod}+3" = "workspace number 3";
          "${mod}+4" = "workspace number 4";
          "${mod}+5" = "workspace number 5";
          "${mod}+6" = "workspace number 6";
          "${mod}+7" = "workspace number 7";
          "${mod}+8" = "workspace number 8";
          "${mod}+9" = "workspace number 9";

          # Move to workspace
          "${mod}+Shift+1" = "move container to workspace number 1";
          "${mod}+Shift+2" = "move container to workspace number 2";
          "${mod}+Shift+3" = "move container to workspace number 3";
          "${mod}+Shift+4" = "move container to workspace number 4";
          "${mod}+Shift+5" = "move container to workspace number 5";
          "${mod}+Shift+6" = "move container to workspace number 6";
          "${mod}+Shift+7" = "move container to workspace number 7";
          "${mod}+Shift+8" = "move container to workspace number 8";
          "${mod}+Shift+9" = "move container to workspace number 9";

          # Workspace navigation
          "${mod}+Tab" = "workspace back_and_forth";
          "${mod}+Shift+Tab" = "move container to workspace back_and_forth; workspace back_and_forth";

          # Multi-monitor
          "${mod}+period" = "focus output right";
          "${mod}+Shift+period" = "move workspace to output right";

          # Scratchpad
          "${mod}+s" = "scratchpad show";
          "${mod}+Shift+s" = "move scratchpad";

          # Screenshots
          "Print" = "exec grim - | wl-copy";
          "Shift+Print" = "exec grim -g \"$(slurp)\" - | wl-copy";
          "${mod}+Print" = "exec grim ~/Pictures/screenshot-$(date +%Y%m%d-%H%M%S).png";

          # Lock
          "${mod}+Escape" = "exec swaylock -f";

          # Media keys
          "XF86AudioRaiseVolume" = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+";
          "XF86AudioLowerVolume" = "exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
          "XF86AudioMute" = "exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
          "XF86AudioMicMute" = "exec wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
          "XF86MonBrightnessUp" = "exec brightnessctl set 5%+";
          "XF86MonBrightnessDown" = "exec brightnessctl set 5%-";

          # Resize mode
          "${mod}+r" = "mode resize";

          # Noctalia shell panels
          "${mod}+n" = "exec noctalia msg panel-toggle control-center notifications";
          "${mod}+o" = "exec noctalia msg panel-toggle control-center";
          "${mod}+p" = "exec noctalia msg panel-toggle session";
        };

      modes = {
        resize = {
          "h" = "resize shrink width 50 px";
          "j" = "resize grow height 50 px";
          "k" = "resize shrink height 50 px";
          "l" = "resize grow width 50 px";
          "Left" = "resize shrink width 50 px";
          "Down" = "resize grow height 50 px";
          "Up" = "resize shrink height 50 px";
          "Right" = "resize grow width 50 px";
          "Return" = "mode default";
          "Escape" = "mode default";
        };
      };
    };

    extraConfig = ''
      seat seat0 xcursor_theme Vanilla-DMZ 24
      default_border pixel 2
      hide_edge_borders --i3 smart

      # SwayFX blur behind translucent windows (Ghostty's background-opacity).
      # Spread is roughly radius * 2^passes, so ~28 (a touch stronger than Ghostty's macOS 20).
      blur enable
      blur_passes 2
      blur_radius 7

      bindswitch --reload --locked lid:on output eDP-1 disable
      bindswitch --reload --locked lid:off output eDP-1 enable
    '';
  };

  home.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    XDG_CURRENT_DESKTOP = "sway";
    XDG_SESSION_DESKTOP = "sway";
    MOZ_ENABLE_WAYLAND = "1";
  };
}
