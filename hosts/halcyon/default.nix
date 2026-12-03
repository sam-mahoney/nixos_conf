{ pkgs, ... }:

let
  host = "halcyon";
in
{
  imports = [
    ../../modules/darwin/system.nix
    ../../modules/darwin/llama-cpp.nix
  ];

  networking = {
    computerName = host;
    hostName = host;
    localHostName = host;
  };

  environment.systemPackages = with pkgs; [
    discord
    anki-bin
  ];

  homebrew.casks = [
    "hammerspoon"
    "anytype"
    "mullvad-vpn"
    "notion"
    "balenaetcher"
    "cold-turkey-blocker"
    "wifiman"
    "timing"
  ];

  homebrew.masApps = {
    Xcode = 497799835;
  };
}
