{ self, ... }:
{
  # one instructions file and one skills folder (agents/ in this repo) shared by Claude Code, Codex and agy.
  # The links point into ~/.dotfiles rather than the store, so edits from any tool land in the repo.
  flake.homeModules.agents =
    { config, ... }:
    let
      link = path: config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles/agents/${path}";
    in
    {
      imports = [ self.homeModules.sops ];

      home.file = {
        ".claude/CLAUDE.md".source = link "AGENTS.md";
        ".codex/AGENTS.md".source = link "AGENTS.md";
        ".gemini/GEMINI.md".source = link "AGENTS.md";

        ".agents/skills".source = link "skills"; # Codex
        ".gemini/config/skills".source = link "skills"; # agy
        # Claude keeps account-synced skills in ~/.claude/skills too, so each skill is linked by name
        ".claude/skills/figures-slides-papers".source = link "skills/figures-slides-papers";
      };

      # the private part of "About Vignesh", which AGENTS.md points to; edit it with `sops agents/about.md`
      sops.secrets.agents-about = {
        sopsFile = ../../../agents/about.md;
        format = "binary";
        path = "${config.home.homeDirectory}/.config/agents/about.md";
      };
    };
}
