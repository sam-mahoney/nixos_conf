{
  config,
  lib,
  pkgs,
  theme,
  ...
}:

let
  p = theme.palette;
  # Leaves the cell unpainted so Ghostty's background shows through
  unpainted = "reset";

  # herdr's focus_pane_* actions stop at the edge of the screen and have no wrap option.
  # This moves focus the same way, but at the edge jumps to the far pane on the other side.
  focusWrap = pkgs.writeShellApplication {
    name = "herdr-focus-wrap";
    runtimeInputs = [
      config.programs.herdr.package
      pkgs.jq
    ];
    text = ''
      dir="$1" back="$2" pane="$HERDR_ACTIVE_PANE_ID"
      neighbour() {
        herdr pane neighbor --direction "$1" --pane "$2" \
          | jq -r '.result.neighbor.neighbor_pane_id // empty'
      }
      if [ -n "$(neighbour "$dir" "$pane")" ]; then
        exec herdr pane focus --direction "$dir" --pane "$pane"
      fi
      # Walk to the far side, then focus it from the pane beside it
      beside=""
      while next="$(neighbour "$back" "$pane")" && [ -n "$next" ]; do
        beside="$pane" pane="$next"
      done
      [ -z "$beside" ] || exec herdr pane focus --direction "$back" --pane "$beside"
    '';
  };
  focusKey = key: dir: back: {
    key = "prefix+${key}";
    type = "shell";
    command = "${lib.getExe focusWrap} ${dir} ${back}";
    description = "focus pane ${dir}, wrapping";
  };
in
{
  programs.herdr = {
    enable = true;

    settings = {
      # config.toml is a read-only store link, so herdr can't record that onboarding ran
      onboarding = false;

      # Nix owns the version
      update.version_check = false;

      terminal.default_shell = "${pkgs.zsh}/bin/zsh";

      theme = {
        # Anything without a token below follows Ghostty's ANSI palette
        name = "terminal";
        custom = {
          accent = p.blue;
          panel_bg = unpainted;
          sidebar_bg = unpainted;
          active_row_bg = p.gray5;
          selection_bg = p.gray5;
          surface0 = p.bg_alt;
          surface1 = p.gray5;
          surface_dim = p.bg;
          overlay0 = p.gray4;
          overlay1 = p.gray3;
          text = p.fg_bright;
          subtext0 = p.gray1;
          mauve = p.purple;
          green = p.green;
          # Oxocarbon has no yellow or orange; pink fills both, as in theme.ansi
          yellow = p.pink;
          peach = p.pink;
          red = p.red;
          blue = p.blue;
          teal = p.teal;
        };
      };

      ui = {
        accent = p.blue;
        tab_bar_position = "bottom";
        tab_bar_right = [
          {
            type = "datetime";
            format = "%Y-%m-%d %H:%M";
          }
        ];
        # New tabs open straight away with a numbered name
        prompt_new_tab_name = false;
        # Agent finished or needs input: toast inside herdr, no sound
        toast.delivery = "herdr";
        sound.enabled = false;
        # Agents that need attention sort to the top of the sidebar
        agent_panel_sort = "priority";
        # Claude Code puts its current task in the terminal title; show that, not just "claude"
        sidebar.agents.rows_by_agent.claude = [
          [
            "state_icon"
            "workspace"
            "tab"
          ]
          [ "terminal_title_stripped" ]
        ];
      };

      # Unlisted actions keep herdr's defaults, which already match the old tmux
      # binds: c new tab, n/p next/previous, 1-9 switch, h/j/k/l focus, x close,
      # z zoom, [ copy mode (vi keys), w workspace picker, b sidebar.
      keys = {
        prefix = "ctrl+a";
        detach = "prefix+d";

        split_vertical = [
          "prefix+|"
          "prefix+backslash"
        ];
        split_horizontal = "prefix+minus";

        # h/j/k/l move between panes and wrap round (see focusWrap)
        focus_pane_left = "";
        focus_pane_down = "";
        focus_pane_up = "";
        focus_pane_right = "";
        command = [
          (focusKey "h" "left" "right")
          (focusKey "j" "down" "up")
          (focusKey "k" "up" "down")
          (focusKey "l" "right" "left")
        ];

        # Shift+h/j/k/l resizes; herdr's default for these is swapping panes
        resize_pane_left = "prefix+shift+h";
        resize_pane_down = "prefix+shift+j";
        resize_pane_up = "prefix+shift+k";
        resize_pane_right = "prefix+shift+l";
        swap_pane_left = "";
        swap_pane_down = "";
        swap_pane_up = "";
        swap_pane_right = "";

        reload_config = "prefix+r";
        resize_mode = "prefix+shift+r";
      };
    };
  };
}
