{ config, lib, pkgs, theme, ... }:

let
  p = theme.palette;
  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;

  # Ghostty's palette is 16 indexed entries: normal 0-7, bright 8-15
  ansiOrder = [ "black" "red" "green" "yellow" "blue" "magenta" "cyan" "white" ];
  ansiColours =
    map (c: theme.ansi.normal.${c}) ansiOrder ++ map (c: theme.ansi.bright.${c}) ansiOrder;

  # Every window opens into herdr, which provides the tabs. All windows attach to the
  # same persistent session, each with its own view, so closing a window keeps your work.
  herdr = lib.getExe config.programs.herdr.package;

  # Ghostty's own tabs stay unused: AeroSpace tiles each native macOS tab as a
  # separate window. The usual tab shortcuts send herdr keys instead (prefix Ctrl+a = \x01).
  prefixKey = k: "text:\\x01${k}";
  tabKeybinds =
    [
      "ctrl+tab=${prefixKey "n"}"
      "ctrl+shift+tab=${prefixKey "p"}"
      "super+t=${prefixKey "c"}"
    ]
    ++ superDigits prefixKey
    ++ lib.optionals isDarwin [
      "super+shift+]=${prefixKey "n"}"
      "super+shift+[=${prefixKey "p"}"
    ]
    ++ lib.optionals isLinux [
      "ctrl+shift+t=${prefixKey "c"}"
      "ctrl+page_down=${prefixKey "n"}"
      "ctrl+page_up=${prefixKey "p"}"
    ];

  # The same shortcuts on Ghostty's own tabs, for plain windows without herdr.
  nativeTabKeybinds =
    [
      "ctrl+tab=next_tab"
      "ctrl+shift+tab=previous_tab"
      "super+t=new_tab"
    ]
    ++ superDigits (k: "goto_tab:${k}")
    ++ lib.optionals isDarwin [
      "super+shift+]=next_tab"
      "super+shift+[=previous_tab"
    ]
    ++ lib.optionals isLinux [
      "ctrl+shift+t=new_tab"
      "ctrl+page_down=next_tab"
      "ctrl+page_up=previous_tab"
    ];

  # Ghostty binds both the character and the physical key, so override both
  superDigits =
    action:
    lib.concatMap (
      n:
      let
        k = toString n;
      in
      [
        "super+${k}=${action k}"
        "super+digit_${k}=${action k}"
      ]
    ) (lib.range 1 9);

  # Holding Super (Cmd on macOS) stands in for the herdr prefix, the way Alt drives
  # the window manager. Values are the key herdr expects after its prefix.
  superKeys = {
    # Move between panes
    "h" = "h";
    "j" = "j";
    "k" = "k";
    "l" = "l";
    # Resize
    "shift+h" = "H";
    "shift+j" = "J";
    "shift+k" = "K";
    "shift+l" = "L";
    # Zoom, go to, open notification, sidebar
    "z" = "z";
    "g" = "g";
    "o" = "o";
    "b" = "b";
  };
  superKeybinds = lib.mapAttrsToList (trigger: k: "super+${trigger}=${prefixKey k}") superKeys;
  # Plain windows have no herdr to receive them
  superUnbinds = map (trigger: "super+${trigger}=unbind") (lib.attrNames superKeys);
in
{
  # Loaded on top of the main config by Alt+Shift+Enter (sway.nix, aerospace.nix):
  # an ordinary shell instead of herdr. The empty value resets initial-command.
  xdg.configFile."ghostty/plain".text = ''
    initial-command =
    ${lib.concatMapStringsSep "\n" (k: "keybind = ${k}") (nativeTabKeybinds ++ superUnbinds)}
  '';

  programs.ghostty = {
    enable = true;
    # On macOS nix-darwin installs Ghostty.app (nixGuiApps in modules/darwin/system.nix) so it
    # lands in /Applications/Nix Apps; Home Manager app linking is off there, so only write config.
    package = if isDarwin then null else pkgs.ghostty;
    # Sway launches a fresh process per window, so skip the background daemon
    systemd.enable = false;

    themes.oxocarbon = {
      # True black so OLED pixels switch off
      background = p.black;
      foreground = p.fg_bright;
      cursor-color = p.blue;
      cursor-text = p.bg;
      selection-background = p.gray5;
      selection-foreground = "cell-foreground";
      palette = lib.imap0 (i: c: "${toString i}=${c}") ansiColours;
    };

    settings = {
      theme = "oxocarbon";

      font-family = theme.fonts.mono;
      font-size = 12;

      # Solid black. nvim and herdr leave their backgrounds unpainted (NONE/reset), so they
      # show this too; lowering it makes all three translucent together.
      # macOS only applies a change after Ghostty fully restarts (close and reopen windows)
      background-opacity = 1.0;

      window-padding-x = 4;
      window-padding-y = 4;
      # Frameless. On macOS this also disables native tabs, which is what we want (see tabKeybinds).
      window-decoration = "none";
      split-divider-color = p.gray5;

      # The first surface of each window runs herdr; Ghostty splits get a plain shell
      initial-command = herdr;
      # Linux defaults to one shared process, which would skip initial-command for new windows
      gtk-single-instance = false;
      keybind = tabKeybinds ++ superKeybinds;

      copy-on-select = "clipboard";

      # ssh-env: remote hosts rarely ship xterm-ghostty terminfo, so ssh gets xterm-256color.
      # sudo: keeps Ghostty's terminfo visible to `sudo nvim` and friends.
      shell-integration-features = "sudo,ssh-env";

      # AeroSpace opens a new instance per window (open -na), so let each exit with its window
      quit-after-last-window-closed = true;
      # Nix owns the version; stop Sparkle trying to update a read-only store path
      auto-update = "off";
    };
  };

  # Default terminal for anything that asks: Noctalia reads $TERMINAL,
  # GIO and Terminal=true desktop entries go through xdg-terminal-exec.
  home.sessionVariables = lib.mkIf isLinux { TERMINAL = "ghostty"; };
  xdg.terminal-exec = lib.mkIf isLinux {
    enable = true;
    settings.default = [ "com.mitchellh.ghostty.desktop" ];
  };
}
