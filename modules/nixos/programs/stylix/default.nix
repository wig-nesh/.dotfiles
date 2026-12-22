{ inputs, ... }:
{
  flake.nixosModules.stylix =
    {
      pkgs,
      ...
    }:
    {
      imports = [ inputs.stylix.nixosModules.stylix ];
      stylix = {
        enable = true;
        autoEnable = true;
        # neutral black/gray base for static targets (stylix's wallpaper-derived scheme picked
        # dark red as a background shade). The wallpaper accent comes live from noctalia templates
        # (noctalia, kitty, fzf, vscode, firefox, gtk).
        base16Scheme = "${pkgs.base16-schemes}/share/themes/black-metal.yaml";
        # base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";
        cursor = {
          package = pkgs.bibata-cursors;
          name = "Bibata-Modern-Classic";
          size = 24;
        };
        fonts = {
          monospace = {
            package = pkgs.nerd-fonts.jetbrains-mono;
            name = "JetBrainsMono Nerd Font Mono";
          };
          sansSerif = {
            package = inputs.apple-fonts.packages.${pkgs.stdenv.hostPlatform.system}.sf-pro-nerd;
            name = "SFProDisplay Nerd Font";
          };
          serif = {
            package = inputs.apple-fonts.packages.${pkgs.stdenv.hostPlatform.system}.sf-pro-nerd;
            name = "SFProDisplay Nerd Font";
          };
          emoji = {
            package = pkgs.noto-fonts-color-emoji;
            name = "Noto Color Emoji";
          };
          sizes = {
            applications = 13;
            desktop = 13;
            popups = 13;
            terminal = 13;
          };
        };
        # also noctalia's default wallpaper (stylix sets programs.noctalia.settings.wallpaper.default)
        image = ../../../../wallpapers/dsotm.png;
        polarity = "dark";
      };
    };
}
