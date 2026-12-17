{ pkgs, user, ... }:

{
  imports = [
    ./packages.nix
    ./ghostty.nix
    ./zsh.nix
    ./herdr.nix
    ./neovim.nix
    ./vscode.nix
    ./git.nix
    ./opencode.nix
    ./claude.nix
    ./pi.nix
  ];

  home.username = user;
  home.homeDirectory =
    if pkgs.stdenv.hostPlatform.isDarwin then "/Users/${user}" else "/home/${user}";
  home.stateVersion = "25.11";

  programs.firefox.enable = pkgs.stdenv.hostPlatform.isLinux;
  programs.firefox.configPath = ".mozilla/firefox";

  home.file.".steampipe/config/aws.spc".text = ''
    connection "default" {
      plugin = "aws"
    }

    connection "dev" {
      plugin  = "aws"
      profile = "dev"
    }
  '';
}
