{ inputs, self, ... }:
{
  # wheeljack: HP laptop, Intel Core Ultra 7 255H + Arc 140T iGPU (hardware in ./hardware.nix)
  flake.nixosConfigurations.wheeljack = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.hostWheeljack
    ];
  };

  flake.nixosModules.hostWheeljack = {
    imports = [
      self.nixosModules.laptop-bundle
    ];

    # laptop panel (names from `niri msg outputs`)
    home-manager.users.wignesh.programs.niri.settings.outputs."eDP-1" = {
      mode = {
        width = 2880;
        height = 1800;
        refresh = 120.001;
      };
      scale = 1.5;
      position = {
        x = 0;
        y = 0;
      };
    };

    home-manager.users.wignesh.programs.niri.settings.outputs."HDMI-A-1" = {
      mode = {
        width = 3840;
        height = 2160;
        refresh = 60.0;
      };
      scale = 1.25;
      position = {
        x = 1920;
        y = -364;
      };
    };

    home-manager.users.wignesh.programs.niri.settings.input.mouse.accel-speed = 0.2;

    # lock when the lid closes, also when the lid button on the bar keeps the machine running
    home-manager.users.wignesh.programs.niri.settings.switch-events.lid-close.action.spawn = [
      "noctalia"
      "msg"
      "session"
      "lock"
    ];

    networking.hostName = "wheeljack";
    # the NixOS release wheeljack was first installed with; match its generated configuration.nix
    system.stateVersion = "26.11";
  };
}
