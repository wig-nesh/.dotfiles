{
  # Cloudflare WARP in normal "warp" mode, with campus/infrastructure domains kept out of the
  # tunnel (ported from github.com/MostlyKIGuess/nix-flake-public, nixos/modules/services/warp.nix).
  # Private ranges like 10.0.0.0/8 are already excluded by WARP's defaults.
  #
  # Excluded hosts and DNS fallback domains are (re)applied at boot by warp-split-tunnel.service.
  # Add new ones here, not with warp-cli. The service only adds: to remove one, delete it here
  # and run `warp-cli tunnel host remove <host>` / `warp-cli dns fallback remove <domain>`.
  flake.nixosModules.cloudflare-warp =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      warp-cli = "${config.services.cloudflare-warp.package}/bin/warp-cli --accept-tos";

      # reached directly instead of through WARP
      excludedHosts = [
        "iiit.ac.in"
        "*.iiit.ac.in"
        "courses.iiit.ac.in"
        "dining.iiit.ac.in"
        "cache.nixos.org"
        "download.nvidia.com"
        "scholar.google.com"
        "scholar.google.co.in"
        "google.com"
        "*.google.com"
        "gstatic.com"
        "*.gstatic.com"
        "reddit.com"
        "*.reddit.com"
        "redditstatic.com"
        "*.redditstatic.com"
        "redd.it"
        "*.redd.it"
        "search.brave.com"
        "*.search.brave.com"
        "ieeexplore.ieee.org"
        "steampowered.com"
        "store.steampowered.com"
        "gov.in"
        "www.fellowship.indiaai.gov.in"
        "car-soccer.net"
      ];

      # resolved by the local network's DNS (campus names -> internal 10.x addresses)
      fallbackDomains = [ "iiit.ac.in" ];
    in
    {
      services.cloudflare-warp.enable = true;

      systemd.services.warp-split-tunnel = {
        description = "Apply Cloudflare WARP split tunnel hosts";
        after = [ "cloudflare-warp.service" ];
        requires = [ "cloudflare-warp.service" ];
        wantedBy = [ "multi-user.target" ];
        path = [ pkgs.gnugrep ];
        serviceConfig.Type = "oneshot";
        # list entries look like "  host (CLI exclude)" or "  domain"; match the name exactly
        script = ''
          for _ in $(seq 30); do
            ${warp-cli} status >/dev/null 2>&1 && break
            sleep 1
          done
          current=$(${warp-cli} tunnel host list)
          for h in ${lib.escapeShellArgs excludedHosts}; do
            grep -qE "^  $(printf '%s' "$h" | sed 's/[.*]/\\&/g')( |$)" <<<"$current" \
              || ${warp-cli} tunnel host add "$h"
          done
          fallback=$(${warp-cli} dns fallback list)
          for d in ${lib.escapeShellArgs fallbackDomains}; do
            grep -qE "^  $(printf '%s' "$d" | sed 's/[.*]/\\&/g')( |$)" <<<"$fallback" \
              || ${warp-cli} dns fallback add "$d"
          done
        '';
      };

      # WARP can get stuck after switching networks; if it was connected, reconnect it
      networking.networkmanager.dispatcherScripts = [
        {
          type = "basic";
          source = pkgs.writeShellScript "warp-reconnect" ''
            case "$1" in wl* | en*) ;; *) exit 0 ;; esac
            [ "$2" = up ] || exit 0
            ${warp-cli} status | ${pkgs.gnugrep}/bin/grep -q Connected || exit 0
            ${warp-cli} disconnect
            ${warp-cli} connect
          '';
        }
      ];
    };
}
