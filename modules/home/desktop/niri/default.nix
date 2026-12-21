{ inputs, ... }:
{
  flake.homeModules.niri =
    { pkgs
    , ...
    }:
    {
      imports = [
        inputs.niri-flake.homeModules.niri

        ./_binds.nix
        ./_settings.nix
        ./_rules.nix
      ];
      programs.niri = {
        enable = true;
        # stable niri from nixpkgs (cached on cache.nixos.org); niri-flake is only
        # used for its home module. unstable was: inputs.niri-flake.packages.${pkgs.stdenv.hostPlatform.system}.niri-unstable
        package = pkgs.niri;
        # niri runs xwayland-satellite itself and exports DISPLAY to everything it spawns.
        # (The old standalone systemd service never set DISPLAY, so X11 apps like VLC's
        # Qt5 interface couldn't find a display and exited.)
        settings.xwayland-satellite.path = pkgs.lib.getExe pkgs.xwayland-satellite;
      };

      home.packages = with pkgs; [
        brightnessctl
        wl-clipboard
      ];

      services.playerctld.enable = true;
    };
}
