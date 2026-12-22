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

    # niri uses each monitor's preferred mode until outputs are set here, as on grimlock
    # (names from `niri msg outputs`)

    networking.hostName = "wheeljack";
    # the NixOS release wheeljack was first installed with; match its generated configuration.nix
    system.stateVersion = "26.11";
  };
}
