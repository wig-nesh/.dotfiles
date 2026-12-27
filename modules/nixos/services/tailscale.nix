{
  # Tailscale set up to run alongside Cloudflare WARP
  # (ported from github.com/MostlyKIGuess/nix-flake-public, nixos/modules/services/tailscale.nix).
  # Each machine logs in once with `sudo tailscale up` (no auth key, sops is not set up here).
  flake.nixosModules.tailscale =
    { pkgs, ... }:
    let
      # tailscaled marks its own packets with this fwmark; table 65743 is WARP's routing table
      rule = "fwmark 0x80000/0xff0000 lookup 65743 priority 5200";
    in
    {
      services.tailscale = {
        enable = true;
        openFirewall = true;
        extraSetFlags = [
          # WARP owns DNS, so the laptops' names come from /etc/hosts below instead of MagicDNS
          "--accept-dns=false"
          "--operator=wignesh"
        ];
      };

      networking.hosts = {
        "100.109.56.16" = [ "grimlock" "grimlock.tail4619f1.ts.net" ];
        "100.110.149.18" = [ "wheeljack" "wheeljack.tail4619f1.ts.net" ];
      };

      # Tailscale packets have to fit inside the WARP tunnel
      systemd.services.tailscaled.environment.TS_DEBUG_MTU = "1200";

      systemd.services.tailscale-through-warp = {
        description = "Send tailscaled's own traffic through the WARP routing table";
        after = [ "tailscaled.service" "cloudflare-warp.service" ];
        wantedBy = [ "multi-user.target" ];
        path = [ pkgs.iproute2 ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          ip -4 rule del ${rule} 2>/dev/null || true
          ip -6 rule del ${rule} 2>/dev/null || true
          ip -4 rule add ${rule}
          ip -6 rule add ${rule}
        '';
        preStop = ''
          ip -4 rule del ${rule} 2>/dev/null || true
          ip -6 rule del ${rule} 2>/dev/null || true
        '';
      };
    };
}
