{
  flake.nixosModules.tailscale = {
    # each machine logs in once with `sudo tailscale up` (no auth key, sops is not set up here)
    services.tailscale.enable = true;
  };
}
