{ self, inputs, ... }:
{
  flake.homeModules.development-bundle =
    {
      pkgs,
      ...
    }:
    {
      imports = [
        # self.homeModules.atuin
        self.homeModules.direnv
        self.homeModules.vscode
        self.homeModules.agents
      ];

      home.packages = with pkgs; [
        # vscode -> programs.vscode in ../programs/vscode.nix

        # caligula
        nvitop
        gh

        # gemini-cli
        codex
        claude-code
        opencode
        antigravity-cli

        # antigravity
        # inputs.antigravity-nix.packages.${pkgs.stdenv.system}.default
        # inputs.antigravity-nix.packages.${pkgs.stdenv.system}.google-antigravity-ide
        # inputs.antigravity-nix.packages.${pkgs.stdenv.system}.google-antigravity-cli

        # python
        uv

        # Notes
        # obsidian
        # zotero

        # # robotics
        # arduino-cli
        # minicom

        # others
        # (blender.override {
        #   cudaSupport = true;
        #   cudaArches = [ "sm_89" ];
        # })
      ];

    };
}
