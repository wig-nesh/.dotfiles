{
  flake.nixosModules.automatic-timezone =
    {
      services.automatic-timezoned.enable = true;

      # automatic-timezoned authorises itself through geoclue's demo agent, but the gnome
      # module turns enableDemoAgent off, which drops it from geoclue's agent whitelist.
      # geoclue then never answers and automatic-timezoned dies, leaving the clock on UTC.
      # (setting the list replaces the default, so the default entries are repeated here)
      services.geoclue2.whitelistedAgents = [
        "gnome-shell"
        "io.elementary.desktop.agent-geoclue2"
        "geoclue-demo-agent"
      ];
    };
}
