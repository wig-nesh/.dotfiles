{ inputs, self, ... }:
{
  # everything grimlock and wheeljack share; hardware, GPU and monitors live in modules/hosts/<host>
  flake.nixosModules.laptop-bundle = {
    imports = [
      inputs.home-manager.nixosModules.default

      self.nixosModules.common-bundle
      self.nixosModules.user

      # self.nixosModules.hyprland
      self.nixosModules.niri
      self.nixosModules.cloudflare-warp
      self.nixosModules.bluetooth
      # self.nixosModules.btrfs
      self.nixosModules.sleep
      self.nixosModules.zram
      self.nixosModules.ddc

      self.nixosModules.plymouth
      self.nixosModules.stylix

      self.nixosModules.avahi
      self.nixosModules.docker
      self.nixosModules.vpn
      self.nixosModules.tailscale
      self.nixosModules.printing

      self.nixosModules.automatic-timezone
      self.nixosModules.locale
      self.nixosModules.battery
      # self.nixosModules.secure-boot
      self.nixosModules.systemd-boot
      self.nixosModules.gnome

      self.nixosModules.wine
      self.nixosModules.appimage
    ];

    preferences = {
      user = {
        name = "wignesh";
        extraGroups = [
          "networkmanager"
          "wheel"
          "dialout"
          "i2c" # ddcutil (external monitor brightness)
        ];
        useSopsPassword = false;
      };
      # secure-boot.wait-for-network = false;
      boot.wait-for-network = false;
    };

    home-manager = {
      users.wignesh.imports = [ self.homeModules.wignesh ];
      useUserPackages = true;
      useGlobalPkgs = true;
      backupFileExtension = "hm-bak";
    };

    # every port (sshd from the common bundle, dev servers) is open to my own Tailscale devices,
    # and closed to the wifi network
    services.openssh.openFirewall = false;
    networking.firewall.trustedInterfaces = [ "tailscale0" ];

    # USB keyboard and mouse (vendors 258a and 0603): let the configurator tools reach them
    services.udev.extraRules = ''
      KERNEL=="hidraw*", ATTRS{idVendor}=="258a", ATTRS{idProduct}=="010c", MODE="0660", GROUP="users"
      KERNEL=="hidraw*", ATTRS{idVendor}=="0603", ATTRS{idProduct}=="1020", MODE="0660", GROUP="users"
      SUBSYSTEM=="usb", ATTR{idVendor}=="258a", ATTR{idProduct}=="010c", MODE="0660", GROUP="users"
      SUBSYSTEM=="usb", ATTR{idVendor}=="0603", ATTR{idProduct}=="1020", MODE="0660", GROUP="users"
    '';
  };
}
