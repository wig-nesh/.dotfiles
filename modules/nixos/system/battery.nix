{
  flake.nixosModules.battery = {

    services = {
      # Better scheduling for CPU cycles - thanks System76!!!
      system76-scheduler.settings.cfsProfiles.enable = true;

      # Enable TLP (better than gnomes internal power manager)
      tlp = {
        enable = true;
        settings = {
          CPU_BOOST_ON_AC = 1;
          CPU_BOOST_ON_BAT = 0;
          # was performance/performance (+ TLP's default PLATFORM_PROFILE_ON_AC = performance,
          # i.e. ASUS turbo fan curve): the CPU sat boosted and the fans never stopped.
          # intel_pstate "powersave" still scales to max clocks under load; for a long heavy job,
          # write `performance` to /sys/firmware/acpi/platform_profile (reset on next plug event).
          # The dGPU (HDMI monitor) doesn't depend on any of this.
          CPU_SCALING_GOVERNOR_ON_AC = "powersave";
          CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
          CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
          CPU_ENERGY_PERF_POLICY_ON_AC = "balance_performance";
          PLATFORM_PROFILE_ON_AC = "balanced";
          PLATFORM_PROFILE_ON_BAT = "quiet"; # this ASUS offers quiet/balanced/performance
        };
      };

      # Disable GNOMEs power management
      power-profiles-daemon.enable = false;
    };

    # Enable powertop
    # powerManagement.powertop.enable = true;
  };
}
