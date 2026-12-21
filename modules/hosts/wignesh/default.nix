{ inputs, self, ... }:
{
  flake.nixosConfigurations.wignesh = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      self.nixosModules.hostWignesh
    ];
  };

  flake.nixosModules.hostWignesh = {
    imports = [
      inputs.home-manager.nixosModules.default
      inputs.nixos-hardware.nixosModules.asus-zephyrus-gu603h

      self.nixosModules.common-bundle
      self.nixosModules.user

      # self.nixosModules.hyprland
      self.nixosModules.niri
      self.nixosModules.cloudflare-warp
      self.nixosModules.bluetooth
      # self.nixosModules.btrfs
      self.nixosModules.nvidia
      self.nixosModules.sleep
      self.nixosModules.zram
      self.nixosModules.ddc

      self.nixosModules.plymouth
      self.nixosModules.stylix

      self.nixosModules.avahi
      self.nixosModules.docker
      self.nixosModules.vpn
      # self.nixosModules.tailscale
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
      users.wignesh = self.homeModules.wignesh-wignesh;
      useUserPackages = true;
      useGlobalPkgs = true;
      backupFileExtension = "hm-bak";
    };

    services.udev.extraRules = ''
      KERNEL=="hidraw*", ATTRS{idVendor}=="258a", ATTRS{idProduct}=="010c", MODE="0660", GROUP="users"
      KERNEL=="hidraw*", ATTRS{idVendor}=="0603", ATTRS{idProduct}=="1020", MODE="0660", GROUP="users"
      SUBSYSTEM=="usb", ATTR{idVendor}=="258a", ATTR{idProduct}=="010c", MODE="0660", GROUP="users"
      SUBSYSTEM=="usb", ATTR{idVendor}=="0603", ATTR{idProduct}=="1020", MODE="0660", GROUP="users"
    '';

    networking.hostName = "wignesh";
    system.stateVersion = "26.05";
  };
}
