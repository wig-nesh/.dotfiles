{
  # External monitor brightness over DDC/CI (noctalia's brightness.enable_ddcutil drives it).
  # i2c-dev exposes the monitor's i2c bus as /dev/i2c-*; members of the "i2c" group can use it.
  flake.nixosModules.ddc =
    { pkgs, ... }:
    {
      hardware.i2c.enable = true;
      environment.systemPackages = [ pkgs.ddcutil ];
    };
}
