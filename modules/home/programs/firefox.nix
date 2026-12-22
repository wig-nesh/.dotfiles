{ inputs, ... }:
{
  flake.homeModules.firefox =
    {
      pkgs,
      config,
      ...
    }:
    let
      firefoxAddonsPkgs = import inputs.nixpkgs {
        inherit (pkgs.stdenv.hostPlatform) system;
        config.allowUnfree = true;
        overlays = [
          inputs.firefox-addons.overlays.default
        ];
      };
      # not in rycee's firefox-addons; pinned from addons.mozilla.org/firefox/addon/alphaxiv
      alphaxiv = firefoxAddonsPkgs.firefox-addons.buildFirefoxXpiAddon {
        pname = "alphaxiv";
        version = "3.1.0";
        addonId = "contact@alphaxiv.org";
        url = "https://addons.mozilla.org/firefox/downloads/file/5445542/alphaxiv-3.1.0.xpi";
        sha256 = "d8c04f3e6423dbb5f8ff3547afd2e9a1f224290722d7d51094ac1fa55f03b81c";
        meta.license = pkgs.lib.licenses.unfree;
      };
    in
    {
      home.sessionVariables = {
        BROWSER = "firefox";
      };

      # noctalia writes the pywalfox native-messaging host to ~/.mozilla/native-messaging-hosts;
      # this firefox uses the XDG dir (configPath below), so expose it there too
      xdg.configFile."mozilla/native-messaging-hosts/pywalfox.json".source =
        config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.mozilla/native-messaging-hosts/pywalfox.json";

      programs.firefox = {
        enable = true;
        configPath = "${config.xdg.configHome}/mozilla/firefox";
        profiles.default = {
          id = 0;
          name = "Default";

          settings = {
            "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
            # Enable HTTPS-Only Mode
            "dom.security.https_only_mode" = true;
            "dom.security.https_only_mode_ever_enabled" = true;

            # Privacy settings
            "privacy.donottrackheader.enabled" = true;
            "privacy.trackingprotection.enabled" = true;
            "privacy.trackingprotection.socialtracking.enabled" = true;
            "privacy.partition.network_state.ocsp_cache" = true;

            # Disable all sorts of telemetry
            "browser.newtabpage.activity-stream.feeds.telemetry" = false;
            "browser.newtabpage.activity-stream.telemetry" = false;
            "browser.ping-centre.telemetry" = false;
            "toolkit.telemetry.archive.enabled" = false;
            "toolkit.telemetry.bhrPing.enabled" = false;
            "toolkit.telemetry.enabled" = false;
            "toolkit.telemetry.firstShutdownPing.enabled" = false;
            "toolkit.telemetry.hybridContent.enabled" = false;
            "toolkit.telemetry.newProfilePing.enabled" = false;
            "toolkit.telemetry.reportingpolicy.firstRun" = false;
            "toolkit.telemetry.shutdownPingSender.enabled" = false;
            "toolkit.telemetry.unified" = false;
            "toolkit.telemetry.updatePing.enabled" = false;

            # As well as Firefox 'experiments'
            "experiments.activeExperiment" = false;
            "experiments.enabled" = false;
            "experiments.supported" = false;
            "network.allow-experiments" = false;

            # Disable Pocket Integration
            "browser.newtabpage.activity-stream.section.highlights.includePocket" = false;
            "extensions.pocket.enabled" = false;
            "extensions.pocket.api" = "";
            "extensions.pocket.oAuthConsumerKey" = "";
            "extensions.pocket.showHome" = false;
            "extensions.pocket.site" = "";

            # Restore previous session
            "browser.startup.page" = 3;
            # Vertical Tabs
            "sidebar.verticalTabs" = true;
            "sidebar.verticalTabs.dragToPinPromo.dismissed" = true;
            # Firefox 158 "Nova" redesign rounds everything into pills; keep the old look
            "browser.nova.enabled" = false;
            "browser.newtabpage.activity-stream.nova.enabled" = false;
            "sidebar.visibility" = "always-show";

            # Enable extensions by default
            "extensions.autoDisableScopes" = 0;

            # toolbar
            "browser.uiCustomization.state" =
              "{\"placements\":{\"widget-overflow-fixed-list\":[],\"nav-bar\":[\"sidebar-button\",\"back-button\",\"forward-button\",\"stop-reload-button\",\"vertical-spacer\",\"customizableui-special-spring1\",\"urlbar-container\",\"customizableui-special-spring2\",\"downloads-button\",\"unified-extensions-button\",\"firefox-view-button\",\"alltabs-button\"],\"toolbar-menubar\":[\"menubar-items\"],\"TabsToolbar\":[],\"vertical-tabs\":[\"tabbrowser-tabs\"],\"PersonalToolbar\":[\"personal-bookmarks\"]},\"dirtyAreaCache\":[\"nav-bar\",\"PersonalToolbar\",\"unified-extensions-area\",\"toolbar-menubar\",\"TabsToolbar\",\"vertical-tabs\"],\"currentVersion\":23,\"newElementCount\":9}";

            # Home
            "browser.newtabpage.activity-stream.feeds.section.topstories" = false;
            "browser.newtabpage.activity-stream.showSponsored" = false;
            "browser.newtabpage.activity-stream.showSponsoredCheckboxes" = false;
            "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
            "browser.newtabpage.activity-stream.topSitesRows" = 2;

            # Disable password saving prompts
            "signon.rememberSignons" = false;
            "signon.autofillForms" = false;
            "signon.generation.enabled" = false;
          };

          # squarer UI: shrink corner radii (tabs, urlbar, buttons, menus)
          userChrome = ''
            :root {
              --tab-border-radius: 0px !important;
              --toolbarbutton-border-radius: 2px !important;
              --urlbar-border-radius: 2px !important;
              --arrowpanel-border-radius: 4px !important;
              --border-radius-small: 2px !important;
              --border-radius-medium: 3px !important;
              --border-radius-large: 4px !important;
              --border-radius-xlarge: 4px !important;
            }
          '';

          extensions = {
            force = true;
            packages = with firefoxAddonsPkgs.firefox-addons; [
              ublock-origin
              sponsorblock
              zotero-connector
              bitwarden
              improved-tube
              # firefox-color # stylix colors; replaced by pywalfox (noctalia, from the wallpaper)
              pywalfox
              alphaxiv
            ];
            settings = {
              "uBlock0@raymondhill.net".settings = {
                selectedFilterLists = [
                  "ublock-filters"
                  "ublock-badware"
                  "ublock-privacy"
                  "ublock-unbreak"
                  "ublock-quick-fixes"
                ];
              };

              "{3c6bf0cc-3ae2-42fb-9993-0d33104fdcaf}".settings = {
                remove_home_page_shorts = true;
                theme = "black";
                ads = "block_all";
                hide_banner_ads = true;
                hide_sponsored_videos_home = true;
                mark_watched_videos = true;
                track_watched_videos = true;
                player_subtitles = "enabled";
                subtitles_language = "en";
                auto_generate = true;
              };
            };
          };

        };
        policies = {
          ExtensionSettings = {
            "uBlock0@raymondhill.net" = {
              default_area = "menupanel";
              private_browsing = true;
            };
            "sponsorBlocker@ajay.app" = {
              default_area = "menupanel";
            };
            "@testpilot-containers" = {
              default_area = "menupanel";
            };
            "zotero@chnm.gmu.edu" = {
              default_area = "navbar";
            };
            "{3c6bf0cc-3ae2-42fb-9993-0d33104fdcaf}" = {
              default_area = "menupanel";
            };
            "FirefoxColor@mozilla.com" = {
              default_area = "menupanel";
            };
          };
        };
      };
    };
}
