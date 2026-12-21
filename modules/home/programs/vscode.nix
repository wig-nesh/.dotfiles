{
  flake.homeModules.vscode =
    {
      ...
    }:
    {
      # settings.json is read-only: change settings here, not in the VS Code UI.
      programs.vscode = {
        enable = true;
        mutableExtensionsDir = true; # extensions installed from VS Code keep working
        profiles.default.userSettings = {
          # extension noctalia.noctaliatheme (0.0.5) must be installed from the marketplace;
          # noctalia rewrites its colors from the current wallpaper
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
