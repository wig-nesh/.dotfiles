{ inputs, ... }:
{
  flake.homeModules.vscode =
    {
      pkgs,
      config,
      ...
    }:
    let
      # every VS Code marketplace extension, limited to versions this VS Code can run
      marketplace =
        (import inputs.nixpkgs {
          inherit (pkgs.stdenv.hostPlatform) system;
          config.allowUnfree = true;
          overlays = [ inputs.nix-vscode-extensions.overlays.default ];
        }).nix-vscode-extensions.forVSCodeVersion
          config.programs.vscode.package.version;
    in
    {
      # settings.json is read-only: change settings here, not in the VS Code UI.
      programs.vscode = {
        enable = true;
        mutableExtensionsDir = true; # extensions installed from VS Code keep working
        profiles.default.extensions = with marketplace.vscode-marketplace; [
          catppuccin.catppuccin-vsc
          catppuccin.catppuccin-vsc-icons
          ms-vscode.cpptools-themes

          bbenoist.nix
          eamodio.gitlens

          ms-python.python
          ms-python.debugpy
          ms-python.vscode-pylance
          ms-python.vscode-python-envs
          ms-toolsai.jupyter
          ms-toolsai.jupyter-keymap
          ms-toolsai.jupyter-renderers
          ms-toolsai.vscode-jupyter-cell-tags
          ms-toolsai.vscode-jupyter-slideshow

          ms-vscode-remote.remote-ssh
          ms-vscode-remote.remote-ssh-edit
          ms-vscode-remote.remote-containers
          ms-vscode.remote-explorer

          tatsy.vscode-3d-preview
          tialki.tex-preview
          tomoki1207.pdf
          morningfrog.urdf-visualizer
          openai.codex-audio
        ];
        profiles.default.userSettings = {
          "workbench.colorTheme" = "Dark 2026";
          "workbench.iconTheme" = "catppuccin-mocha";
          "claudeCode.preferredLocation" = "panel";
          "workbench.editorAssociations" = {
            "*.copilotmd" = "vscode.markdown.preview.editor";
            "*.obj" = "3dpreview.viewer";
          };
          "chat.remoteAgentHosts" = [ ];
          "chat.viewSessions.orientation" = "stacked";
          "github.copilot.nextEditSuggestions.eagerness" = "high";
          "files.autoSave" = "afterDelay";
          "claudeStatus.displayMode" = "percent";
          "tabnine.experimentalAutoImports" = true;
        };
      };
    };
}
