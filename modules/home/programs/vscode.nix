{ inputs, ... }:
{
  flake.homeModules.vscode =
    {
      pkgs,
      lib,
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

      # noctalia's vscode template writes the wallpaper colors to this exact path, so the theme
      # extension must be a writable copy there rather than a read-only link into the Nix store
      noctaliaThemeDir = "${config.home.homeDirectory}/.vscode/extensions/noctalia.noctaliatheme-0.0.5";
      noctaliaTheme = pkgs.vscode-utils.extensionFromVscodeMarketplace {
        publisher = "noctalia";
        name = "noctaliatheme";
        version = "0.0.5";
        hash = "sha256-aTSk3yYkBw5GrD0CbRL2wo3SlBffzBTDe1pZoZa1URQ=";
      };
    in
    {
      # copied only when missing, so the colors noctalia wrote are kept across switches
      home.activation.noctaliaVscodeTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        if [ ! -e "${noctaliaThemeDir}/package.json" ]; then
          run mkdir -p "${noctaliaThemeDir}"
          run cp -r --no-preserve=mode "${noctaliaTheme}/share/vscode/extensions/noctalia.noctaliatheme/." "${noctaliaThemeDir}/"
        fi
      '';

      # settings.json is read-only: change settings here, not in the VS Code UI.
      programs.vscode = {
        enable = true;
        mutableExtensionsDir = true; # extensions installed from VS Code keep working
        profiles.default.extensions = with marketplace.vscode-marketplace; [
          # noctalia.noctaliatheme is copied in by home.activation.noctaliaVscodeTheme above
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
          "workbench.colorTheme" = "NoctaliaTheme";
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
