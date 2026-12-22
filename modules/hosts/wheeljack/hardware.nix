{
  # wheeljack's generated hardware-configuration.nix (disks), plus the Intel CPU/iGPU setup of
  # `bunny` from github.com/MostlyKIGuess/nix-flake-public (same HP / Core Ultra 7 255H hardware).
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

      # disk layout: unencrypted ext4 root, no swap partition (zram from the laptop bundle)
      fileSystems."/" = {
        device = "/dev/disk/by-uuid/88553568-7a16-4217-9936-a90245ddda9a";
        fsType = "ext4";
      };

      fileSystems."/boot" = {
        device = "/dev/disk/by-uuid/8F64-83B0";
        fsType = "vfat";
        options = [
          "fmask=0077"
          "dmask=0077"
        ];
      };

      swapDevices = [ ];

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
