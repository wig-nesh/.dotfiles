{
  flake.homeModules.stylix =
    { pkgs
    , ...
    }:
    {
      stylix = {
        enable = true;
        autoEnable = true;
        icons = {
          enable = true;
          package = pkgs.papirus-icon-theme;
          light = "Papirus-Light";
          dark = "Papirus-Dark";
        };
        targets = {
          firefox = {
            colorTheme.enable = false; # pywalfox + noctalia instead
            profileNames = [ "default" ];
          };
          ghostty.enable = false;
          # colored live by noctalia templates instead
          kitty.enable = false;
          vscode.enable = false;
          fzf.enable = false;
          gtk.enable = false;
          waybar.enable = false;
          hyprlock.enable = false;
          neovim.enable = false;
          neovide.enable = false;
          tmux.enable = false;
        };
      };
    };
}
