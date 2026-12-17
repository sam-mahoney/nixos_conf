{ config, theme, ... }:

{
  home.file.".aerospace.toml".text = ''
    config-version = 2

    start-at-login = true

    # config-version = 2 no longer infers persistent workspaces from keybindings,
    # so declare the 1-9 set that the workspace/move-node bindings below rely on.
    persistent-workspaces = ['1', '2', '3', '4', '5', '6', '7', '8', '9']

    enable-normalization-flatten-containers = true
    enable-normalization-opposite-orientation-for-nested-containers = true

    accordion-padding = 0

    default-root-container-layout = 'tiles'
    default-root-container-orientation = 'auto'

    on-focused-monitor-changed = ['move-mouse monitor-lazy-center']
    on-focus-changed = ['move-mouse window-lazy-center']

    automatically-unhide-macos-hidden-apps = true

    [key-mapping]
    preset = 'qwerty'

    [gaps]
    # AeroSpace treats omitted values as defaults, so keep the full set (sizes from theme.nix).
    inner.horizontal = ${toString theme.gaps.inner}
    inner.vertical = ${toString theme.gaps.inner}
    outer.left = ${toString theme.gaps.outer}
    outer.right = ${toString theme.gaps.outer}
    outer.top = ${toString theme.gaps.outer}
    outer.bottom = ${toString theme.gaps.outer}

    [mode.main.binding]
    alt-enter = 'exec-and-forget open -na Ghostty'
    # Plain shell without herdr (see ghostty.nix)
    alt-shift-enter = 'exec-and-forget open -na Ghostty --args --config-file=${config.xdg.configHome}/ghostty/plain'
    alt-shift-b = 'exec-and-forget open -a Firefox'

    alt-q = 'close'
    alt-slash = 'layout tiles horizontal vertical'
    alt-comma = 'layout tiles horizontal vertical'
    alt-f = 'fullscreen'
    alt-shift-f = ['layout floating tiling', 'mode main']

    alt-h = 'focus left'
    alt-j = 'focus down'
    alt-k = 'focus up'
    alt-l = 'focus right'

    alt-shift-h = 'move left'
    alt-shift-j = 'move down'
    alt-shift-k = 'move up'
    alt-shift-l = 'move right'

    alt-shift-minus = 'resize smart -50'
    alt-shift-equal = 'resize smart +50'

    alt-1 = 'workspace 1'
    alt-2 = 'workspace 2'
    alt-3 = 'workspace 3'
    alt-4 = 'workspace 4'
    alt-5 = 'workspace 5'
    alt-6 = 'workspace 6'
    alt-7 = 'workspace 7'
    alt-8 = 'workspace 8'
    alt-9 = 'workspace 9'

    alt-shift-1 = 'move-node-to-workspace 1'
    alt-shift-2 = 'move-node-to-workspace 2'
    alt-shift-3 = 'move-node-to-workspace 3'
    alt-shift-4 = 'move-node-to-workspace 4'
    alt-shift-5 = 'move-node-to-workspace 5'
    alt-shift-6 = 'move-node-to-workspace 6'
    alt-shift-7 = 'move-node-to-workspace 7'
    alt-shift-8 = 'move-node-to-workspace 8'
    alt-shift-9 = 'move-node-to-workspace 9'

    alt-tab = 'workspace-back-and-forth'
    alt-shift-tab = 'move-workspace-to-monitor --wrap-around next'
    alt-shift-semicolon = 'mode service'

    [mode.service.binding]
    esc = ['reload-config', 'mode main']
    r = ['flatten-workspace-tree', 'mode main']
    f = ['layout floating tiling', 'mode main']
    backspace = ['close-all-windows-but-current', 'mode main']
    alt-shift-h = ['join-with left', 'mode main']
    alt-shift-j = ['join-with down', 'mode main']
    alt-shift-k = ['join-with up', 'mode main']
    alt-shift-l = ['join-with right', 'mode main']

    [[on-window-detected]]
    if.app-id = 'org.mozilla.firefox'
    run = 'move-node-to-workspace 4'

    [[on-window-detected]]
    if.app-id = 'org.torproject.torbrowser'
    run = ['layout floating', 'move-node-to-workspace 4']

    [[on-window-detected]]
    if.app-id = 'com.tinyspeck.slackmacgap'
    run = 'move-node-to-workspace 9'
  '';
}
