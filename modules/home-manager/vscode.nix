{ pkgs, theme, ... }:

# VSCode setup tuned for reading first, light editing second. Autosave is on
# but format-on-save stays off and suggestions are limited to code so the editor still
# behaves like a code browser. Add language servers per-project via direnv
# rather than enabling them globally here.
let
  p = theme.palette;
  monoFont = theme.fonts.mono;
in
{
  programs.vscode = {
    enable = true;
    mutableExtensionsDir = false;

    profiles.default = {
      extensions = with pkgs.vscode-extensions; [
        eamodio.gitlens
        usernamehw.errorlens
        pkief.material-icon-theme
        jnoortheen.nix-ide
        vscodevim.vim
        ms-python.python
        ms-python.vscode-pylance
        ms-vscode.cpptools
        anthropic.claude-code
      ];

      userSettings = {
        # Sticky scroll pins the current function/class header at the top of
        # the viewport — single most useful reading feature in modern VSCode.
        "editor.stickyScroll.enabled" = true;
        "editor.stickyScroll.maxLineCount" = 8;

        "editor.minimap.enabled" = false;

        "editor.bracketPairColorization.enabled" = true;
        "editor.guides.bracketPairs" = "active";
        "editor.guides.indentation" = true;
        "editor.renderWhitespace" = "boundary";
        "editor.wordWrap" = "off";
        "editor.smoothScrolling" = true;
        "editor.cursorSmoothCaretAnimation" = "on";
        "editor.showFoldingControls" = "always";
        "editor.foldingStrategy" = "indentation";
        "editor.linkedEditing" = true;
        "editor.semanticHighlighting.enabled" = true;
        "editor.inlayHints.enabled" = "offUnlessPressed";

        "breadcrumbs.enabled" = true;
        "breadcrumbs.filePath" = "on";
        "breadcrumbs.symbolPath" = "on";
        "breadcrumbs.symbolSortOrder" = "position";

        # Preview tabs: single-click opens an italicised throwaway tab; only
        # double-click or edit promotes it. Perfect for skimming many files.
        "workbench.editor.enablePreview" = true;
        "workbench.editor.enablePreviewFromQuickOpen" = true;
        "workbench.list.smoothScrolling" = true;
        "workbench.tree.indent" = 16;
        "workbench.tree.renderIndentGuides" = "always";

        # Autosave on a short delay — never lose work, but keep the rest of
        # the write-oriented noise off so the editor still feels calm.
        "files.autoSave" = "afterDelay";
        "files.autoSaveDelay" = 1000;
        "editor.formatOnSave" = false;
        "editor.formatOnPaste" = false;
        "editor.formatOnType" = false;
        # "other" covers code identifiers — locals, constants and params only
        # ever surface through this path, never via trigger characters.
        "editor.quickSuggestions" = {
          other = "on";
          comments = "off";
          strings = "off";
        };
        # Member completion after "." etc.
        "editor.suggestOnTriggerCharacters" = true;
        "editor.parameterHints.enabled" = false;
        "editor.acceptSuggestionOnEnter" = "off";
        "editor.tabCompletion" = "off";

        "editor.fontFamily" = "'${monoFont}', monospace";
        "editor.fontSize" = 13;
        "editor.lineHeight" = 1.5;
        "editor.fontLigatures" = false;
        "terminal.integrated.fontFamily" = "'${monoFont}'";

        "workbench.iconTheme" = "material-icon-theme";
        # Newer VSCode renamed "Default Dark Modern"; the old ID triggers a
        # migration write to the read-only settings.json on every launch.
        "workbench.colorTheme" = "Dark Modern";

        # Shared palette from modules/theme.nix layered onto the base
        # dark theme so colour edits flow through the whole desktop.
        # Surfaces use true black rather than p.bg so OLED pixels switch off.
        "workbench.colorCustomizations" = {
          "editor.background" = p.black;
          "editor.foreground" = p.fg;
          "editorLineNumber.foreground" = p.gray5;
          "editorLineNumber.activeForeground" = p.gray2;
          "editorCursor.foreground" = p.gray1;
          "editor.selectionBackground" = p.gray5;
          "editor.lineHighlightBackground" = p.bg_alt;
          "editor.wordHighlightBackground" = p.bg_alt + "cc";
          "editorWhitespace.foreground" = p.gray5;
          "editorIndentGuide.background1" = p.bg_alt;
          "editorIndentGuide.activeBackground1" = p.gray5;
          "editorBracketMatch.background" = p.bg_alt;
          "editorBracketMatch.border" = p.gray3;

          "sideBar.background" = p.black;
          "sideBar.foreground" = p.fg;
          "sideBarSectionHeader.background" = p.black;
          "activityBar.background" = p.black;
          "activityBar.foreground" = p.fg;
          "activityBar.inactiveForeground" = p.gray4;
          "titleBar.activeBackground" = p.black;
          "titleBar.activeForeground" = p.fg;
          "titleBar.inactiveBackground" = p.black;
          "statusBar.background" = p.black;
          "statusBar.foreground" = p.fg;
          "statusBar.noFolderBackground" = p.black;
          "panel.background" = p.black;
          "panel.border" = p.gray5;
          "editorGroup.border" = p.gray5;
          "tab.activeBackground" = p.bg_alt;
          "tab.inactiveBackground" = p.black;
          "tab.activeForeground" = p.fg_bright;
          "tab.inactiveForeground" = p.gray3;
          "tab.border" = p.black;
          "terminal.background" = p.black;
          "terminal.foreground" = p.fg;
          "errorForeground" = p.red;
          "editorError.foreground" = p.red;
        };

        "telemetry.telemetryLevel" = "off";
        "redhat.telemetry.enabled" = false;
        "update.mode" = "none";
        "extensions.autoUpdate" = false;
        "extensions.autoCheckUpdates" = false;

        # GitLens: inline blame is the single most useful reading aid; code
        # lens is noisy so it stays off.
        "gitlens.currentLine.enabled" = true;
        "gitlens.codeLens.enabled" = false;
        "gitlens.hovers.enabled" = true;
        "gitlens.statusBar.enabled" = true;
        "gitlens.blame.format" = "\${author|10} • \${agoOrDate|14-+}";

        "claudeCode.preferredLocation" = "sidebar";
        "claudeCode.hideOnboarding" = true;

        "nix.enableLanguageServer" = true;
        "nix.serverPath" = "nil";

        "python.analysis.typeCheckingMode" = "standard";

        "files.trimTrailingWhitespace" = false;
        "files.insertFinalNewline" = false;
        "explorer.compactFolders" = false;

        # Vim mode — mirrors neovim.nix preferences (space leader, relative
        # numbers, system clipboard). Ctrl-c/v/f/a are left to VSCode so the
        # editor still feels native outside of motion-heavy work.
        "editor.lineNumbers" = "relative";
        "vim.leader" = "<space>";
        "vim.useSystemClipboard" = true;
        "vim.useCtrlKeys" = true;
        "vim.hlsearch" = true;
        "vim.incsearch" = true;
        "vim.smartRelativeLine" = true;
        "vim.handleKeys" = {
          "<C-c>" = false;
          "<C-v>" = false;
          "<C-x>" = false;
          "<C-f>" = false;
          "<C-a>" = false;
          "<C-z>" = false;
          "<C-y>" = false;
        };
        "vim.insertModeKeyBindings" = [
          { before = [ "j" "k" ]; after = [ "<Esc>" ]; }
        ];
        "vim.normalModeKeyBindingsNonRecursive" = [
          { before = [ "<Esc>" ]; commands = [ ":nohl" ]; }
          { before = [ "<leader>" "f" "f" ]; commands = [ "workbench.action.quickOpen" ]; }
          { before = [ "<leader>" "f" "g" ]; commands = [ "workbench.action.findInFiles" ]; }
          { before = [ "<leader>" "f" "b" ]; commands = [ "workbench.action.showAllEditors" ]; }
          { before = [ "<leader>" "d" "s" ]; commands = [ "workbench.action.gotoSymbol" ]; }
          { before = [ "<leader>" "w" "s" ]; commands = [ "workbench.action.showAllSymbols" ]; }
          { before = [ "<leader>" "c" "a" ]; commands = [ "editor.action.quickFix" ]; }
          { before = [ "<leader>" "r" "n" ]; commands = [ "editor.action.rename" ]; }
          { before = [ "g" "d" ]; commands = [ "editor.action.revealDefinition" ]; }
          { before = [ "g" "D" ]; commands = [ "editor.action.revealDeclaration" ]; }
          { before = [ "g" "r" ]; commands = [ "editor.action.goToReferences" ]; }
          { before = [ "g" "i" ]; commands = [ "editor.action.goToImplementation" ]; }
          { before = [ "K" ]; commands = [ "editor.action.showHover" ]; }
          { before = [ "[" "d" ]; commands = [ "editor.action.marker.prev" ]; }
          { before = [ "]" "d" ]; commands = [ "editor.action.marker.next" ]; }
        ];
      };
    };
  };
}
