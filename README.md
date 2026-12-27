# NixOS Config

Fully copied from [here](https://github.com/mathewp88/.dotfiles).

Hosts are in `modules/hosts/`: `grimlock` (ASUS Zephyrus, RTX 4070) and `wheeljack` (HP, Intel Arc).

## Setting up a new machine

1. Install NixOS, then clone this repo:

   ```bash
   nix-shell -p git --run "git clone https://github.com/wig-nesh/.dotfiles ~/.dotfiles"
   ```

2. For a new host, copy `modules/hosts/wheeljack/` to `modules/hosts/<host>/`, change the name and
   `system.stateVersion` in `default.nix`, and put the disks from
   `/etc/nixos/hardware-configuration.nix` in `hardware.nix`. Then `git add` it, since the flake
   only sees files that git tracks.

3. Switch to it (the first time flakes are not on yet):

   ```bash
   sudo nixos-rebuild switch --flake ~/.dotfiles#<host> --option experimental-features "nix-command flakes"
   ```

   After that, `rebuild` does the same.

4. Register Cloudflare WARP, which each machine does once. Until then `warp-split-tunnel.service`
   fails and the switch reports an error:

   ```bash
   warp-cli registration new
   sudo systemctl restart warp-split-tunnel
   ```

5. Log in to Tailscale with the same account as the other machines:

   ```bash
   sudo tailscale up
   ```

6. Copy the sops age key from a machine that has it, so the secrets in this repo (such as
   `agents/about.md`) can be decrypted. The key is never in the repo:

   ```bash
   mkdir -p ~/.config/sops/age
   scp grimlock:~/.config/sops/age/keys.txt ~/.config/sops/age/
   systemctl --user restart sops-nix
   ```

7. Make an SSH key for this machine and add it to GitHub and the servers:

   ```bash
   ssh-keygen -t ed25519 -f ~/.ssh/id_github
   ```

8. For external monitors, get the output names with `niri msg outputs` and set them in the
   host's `default.nix`.

## Updates

Every Saturday `.github/workflows/update.yml` updates the flake inputs, builds both hosts, and
commits `flake.lock` if both build. Run `git pull` before `rebuild` to get it.
