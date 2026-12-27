{
  flake.nixosModules.networking =
    {
      networking = {
        networkmanager.enable = true;
      };
      # No systemd-resolved: NetworkManager writes /etc/resolv.conf and lookups read it directly.
      # WARP cannot parse NixOS's systemd version ("262.2" has no '-'), so it points resolv.conf at
      # its DNS proxy instead of registering with resolved. With resolved running, lookups go
      # through resolved, which ignores that file, and WARP fails its connectivity check.
      services.resolved.enable = false;
    };
}
