{ inputs, self, ... }:
{
  # grimlock: ASUS Zephyrus (i9-13900H + RTX 4070, PRIME offload)
  flake.nixosConfigurations.grimlock = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.hostGrimlock
    ];
  };

  flake.nixosModules.hostGrimlock = {
    imports = [
      inputs.nixos-hardware.nixosModules.asus-zephyrus-gu603h
      self.nixosModules.laptop-bundle
      self.nixosModules.nvidia
    ];

    # laptop panel plus the LG monitor on HDMI (wired to the 4070)
    home-manager.users.wignesh.programs.niri.settings.outputs = {
      "eDP-1" = {
        mode = {
          width = 2560;
          height = 1600;
          refresh = 240.0;
        };
        position = {
          x = 0;
          y = 0;
        };
      };
      "HDMI-A-1" = {
        mode = {
          width = 3840;
          height = 2160;
          refresh = 60.0;
        };
        position = {
          x = 2048;
          y = -100;
        };
      };
    };

    # machines allowed to ssh in (over Tailscale, see laptop-bundle)
    users.users.wignesh.openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBYtNeR4SlHF4C6ESTrqPkkAXvRJAqUvtrC54o8O5jQ+ wheeljack"
    ];

    networking.hostName = "grimlock";
    system.stateVersion = "26.05";
  };
}
