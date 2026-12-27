{ inputs, ... }:
{
  # secrets are encrypted in this repo for the age key below; copy that key file to each new laptop by hand
  flake.homeModules.sops =
    { config, pkgs, ... }:
    {
      imports = [
        inputs.sops-nix.homeManagerModules.sops
      ];

      home.packages = [
        pkgs.sops
        pkgs.age
      ];

      sops.age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";
    };
}
