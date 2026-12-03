{ config, pkgs, lib, osConfig ? null, ... }:

let
  hostName = osConfig.networking.hostName or "";
  isHelios = pkgs.stdenv.hostPlatform.isLinux && hostName == "helios";
  isWork = builtins.elem hostName [ "helios" "selene" ];
  personalKey = "~/.ssh/${hostName}_personal_ed25519";
  workKey = "~/.ssh/${hostName}_ed25519";
  keychainOpts = lib.optionalString pkgs.stdenv.hostPlatform.isDarwin " -o AddKeysToAgent=yes -o IgnoreUnknown=UseKeychain -o UseKeychain=yes";
  sshWith = key: "ssh -i ${key} -o IdentitiesOnly=yes${keychainOpts}";
in
{
  programs.git = {
    enable = true;

    ignores = [ ".DS_Store" "**/.claude/settings.local.json" ];

    settings = {
      user = {
        name = "Sam Mahoney";
        email = "mahoney@cmui.co.uk";
      };

      core.sshCommand = lib.mkIf isWork (sshWith personalKey);
    };

    includes = lib.optionals isWork [
      {
        condition = "gitdir:~/cydar/";
        contents = {
          user = {
            name = "Sam Mahoney";
            email = "sam.mahoney@cydar.co.uk";
          };
          core.sshCommand = sshWith workKey;
        };
      }
    ];
  };
  
  # Linux only: on darwin this agent would shadow macOS's Keychain-backed
  # ssh-agent, which is what remembers key passphrases across logins.
  services.ssh-agent.enable = pkgs.stdenv.hostPlatform.isLinux;

  programs.ssh = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    enable = true;
    enableDefaultConfig = false;

    settings = {
      "*" = {
        AddKeysToAgent = "yes";
      };
    };
  };

  # Helios-only: ssh-add the two named identity files on login so the
  # passphrase prompt happens once per session, not per key use.
  systemd.user.services.ssh-add-keys = lib.mkIf isHelios {
    Unit = {
      Description = "Pre-load SSH keys into agent";
      After = [ "ssh-agent.service" ];
    };
    Service = {
      Type = "oneshot";
      ExecStart = let
        script = pkgs.writeShellScript "ssh-add-keys" ''
          ${pkgs.openssh}/bin/ssh-add ${personalKey} 2>/dev/null || true
          ${pkgs.openssh}/bin/ssh-add ${workKey} 2>/dev/null || true
        '';
      in "${script}";
      Environment = "SSH_AUTH_SOCK=%t/ssh-agent";
    };
    Install.WantedBy = [ "default.target" ];
  };
}
