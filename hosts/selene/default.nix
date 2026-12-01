{ ... }:

let
  host = "selene";
in
{
  imports = [
    ../../modules/darwin/system.nix
  ];

  networking = {
    computerName = host;
    hostName = host;
    localHostName = host;
  };

  homebrew.casks = [ "microsoft-teams" ];
}
