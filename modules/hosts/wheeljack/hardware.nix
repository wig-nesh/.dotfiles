{
  # Hardware config of `bunny` from github.com/MostlyKIGuess/nix-flake-public (HP, Intel Core
  # Ultra 7 255H, Arc 140T iGPU, no dGPU), hosts/bunny/{hardware-configuration,intel}.nix.
  #
  # REPLACE BEFORE INSTALLING: every UUID below (root, LUKS, /boot, swap) is bunny's disk, not
  # this one. Copy them from `nixos-generate-config --show-hardware-config` on wheeljack.
  flake.nixosModules.hostWheeljack =
    {
      config,
      lib,
      pkgs,
      modulesPath,
      ...
    }:
    {
      imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

      boot.initrd.availableKernelModules = [
        "xhci_pci"
        "thunderbolt"
        "nvme"
        "usb_storage"
        "sd_mod"
      ];
      boot.initrd.kernelModules = [ ];
      boot.kernelModules = [ "kvm-intel" ];
      boot.extraModulePackages = [ ];
      boot.kernelPackages = pkgs.linuxPackages_latest; # Arrow Lake wants a recent kernel

      # disk layout: LUKS-encrypted ext4 root, LUKS-encrypted swap (also used to hibernate)
      fileSystems."/" = {
        device = "/dev/mapper/luks-0a72ba80-9310-400e-a2da-623c407386bb";
        fsType = "ext4";
      };
      boot.initrd.luks.devices."luks-0a72ba80-9310-400e-a2da-623c407386bb".device =
        "/dev/disk/by-uuid/0a72ba80-9310-400e-a2da-623c407386bb";

      fileSystems."/boot" = {
        device = "/dev/disk/by-uuid/3CC0-6496";
        fsType = "vfat";
        options = [
          "fmask=0077"
          "dmask=0077"
        ];
      };

      swapDevices = [ { device = "/dev/mapper/luks-7b86fea6-f837-47c3-a2f3-15ba444bbf69"; } ];
      boot.initrd.luks.devices."luks-7b86fea6-f837-47c3-a2f3-15ba444bbf69".device =
        "/dev/disk/by-uuid/7b86fea6-f837-47c3-a2f3-15ba444bbf69";
      boot.resumeDevice = "/dev/mapper/luks-7b86fea6-f837-47c3-a2f3-15ba444bbf69";

      nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
      networking.useDHCP = lib.mkDefault true;

      # Intel CPU, NPU and Arc iGPU
      hardware.cpu.intel.npu.enable = true;
      hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
      hardware.graphics.extraPackages = with pkgs; [
        intel-media-driver # VA-API (iHD)
        vpl-gpu-rt # oneVPL runtime, used by newer ffmpeg/OBS
        intel-compute-runtime # OpenCL / Level Zero
      ];
      environment.variables.LIBVA_DRIVER_NAME = "iHD";
      services.thermald.enable = true;
      environment.systemPackages = [ pkgs.intel-gpu-tools ]; # intel_gpu_top
    };
}
