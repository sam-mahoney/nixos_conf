{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  # Merged into ~/.claude/settings.json on activation rather than symlinked,
  # because Claude Code writes to that file itself (permissions, /config, /plugin).
  # Only plugins are declared: preferences like effort and model are changed
  # in-session and would be reset on every rebuild.
  settings = {
    enabledPlugins = {
      "clangd-lsp@claude-plugins-official" = true;
      "pyright-lsp@claude-plugins-official" = true;
      "typescript-lsp@claude-plugins-official" = true;
      "gopls-lsp@claude-plugins-official" = true;
      "cc-plugin-you-should-know@builtin" = true;
      "explanatory-output-style@claude-plugins-official" = true;
    };
  };

  settingsFile = pkgs.writeText "claude-settings.json" (builtins.toJSON settings);

  # herdr's Claude integration, declared here instead of `herdr integration install claude`.
  # The hook tells herdr which conversation a pane holds, so it can resume it after a restart.
  herdr = config.programs.herdr.package;
  herdrHookScript = ".claude/hooks/herdr-agent-state.sh";
  # Same entry the installer writes; re-check against it if a herdr update stops resuming.
  herdrHook = pkgs.writeText "claude-herdr-hook.json" (
    builtins.toJSON {
      matcher = "^(startup|resume|clear|compact|fork)$";
      hooks = [
        {
          type = "command";
          command = "bash '${config.home.homeDirectory}/${herdrHookScript}' session";
          timeout = 10;
        }
      ];
    }
  );
  # `*` replaces arrays, so the hook is spliced in separately: drop any earlier
  # herdr entry, keep every other SessionStart hook, append the current one.
  mergeSettings = ''
    (.[0] * .[1])
    | .hooks.SessionStart = (
        (.hooks.SessionStart // [])
        | map(select([.hooks[]?.command // ""] | any(contains("herdr-agent-state.sh")) | not))
      ) + $herdrHook
  '';
in
{
  home.file.".claude/skills/socratic-tutor".source = "${inputs.agent-skills}/socratic-tutor";
  # Lets a Claude session running in a herdr pane drive panes and other agents
  home.file.".claude/skills/herdr".source = "${herdr}/share/skills/herdr/herdr";
  home.file.${herdrHookScript}.source =
    "${herdr}/share/herdr/integrations/claude/herdr-agent-state.sh";

  home.activation.claudeSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    target="$HOME/.claude/settings.json"
    merged="$(mktemp)"
    existing="$target"
    [ -f "$existing" ] || existing=${pkgs.writeText "empty.json" "{}"}
    ${pkgs.jq}/bin/jq -s --slurpfile herdrHook ${herdrHook} ${lib.escapeShellArg mergeSettings} \
      "$existing" ${settingsFile} > "$merged"
    run mkdir -p "$HOME/.claude"
    run install -m 644 "$merged" "$target"
    rm -f "$merged"
  '';
}
