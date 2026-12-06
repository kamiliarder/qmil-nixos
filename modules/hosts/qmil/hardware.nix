{self, inputs, ...}: {

flake.nixosModules.qmilHardware = { config, lib, pkgs, modulesPath, ... }:

{
  imports =
    [ (modulesPath + "/installer/scan/not-detected.nix")
    ];

  # Boot / kernel modules
  boot.initrd.availableKernelModules = [ "nvme" "xhci_pci" "usbhid" "uas" "sd_mod" ];
  # Load amdgpu early so Plymouth / the console come up on the iGPU
  boot.initrd.kernelModules = [ "amdgpu" ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  # Filesystems 
  fileSystems."/" =
    { device = "/dev/disk/by-uuid/143e07c1-06b0-4e62-a1bf-a4f93eba6b62";
      fsType = "ext4";
    };

  fileSystems."/boot" =
    { device = "/dev/disk/by-uuid/7751-09A6";
      fsType = "vfat";
      options = [ "fmask=0077" "dmask=0077" ];
    };

  fileSystems."/home" =
    { device = "/dev/disk/by-uuid/d493d856-ddb2-4a79-8b95-28db80f7ea4d";
      fsType = "ext4";
    };

  boot.kernelParams = [
    "resume=UUID=143e07c1-06b0-4e62-a1bf-a4f93eba6b62"
    "resume_offset=35168256"
  ];

  # swap (also used for hibernate)
  swapDevices = [
    {
      device = "/swapfile";
      size = 18 * 1024; # 18 GiB
    }
  ];

  # CPU: Ryzen 5 (Hawk Point, Zen 4)
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.enableRedistributableFirmware = true; # wifi, bluetooth, amdgpu firmware
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  #amd radeon igpu & rtx 4050 (PRIME offload)
  hardware.graphics = {
    enable = true;
    enable32Bit = true; # for Steam / Wine / 32-bit games
  };

  # "nvidia" must be listed even on Wayland, it is what loads the NVIDIA module.
  # amdgpu first so the iGPU stays the display GPU.
  services.xserver.videoDrivers = [ "amdgpu" "nvidia" ];

  hardware.nvidia = {
    modesetting.enable = true;

    # RTX 40 series (Ada) is supported by the open kernel modules.
    # This option has no default anymore, so it has to be set explicitly.
    open = true;
    nvidiaSettings = true;

    # Needed for suspend/hibernate (you have resume= set up), and lets the dGPU power down fully when idle.
    powerManagement.enable = true;
    powerManagement.finegrained = true;

    # If the build ever breaks against linuxPackages_latest, try
    # `.latest` / `.beta` here, or temporarily switch to the LTS kernel.
    package = config.boot.kernelPackages.nvidiaPackages.stable;

    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true; # gives you the `nvidia-offload <cmd>` wrapper
      };

      #   lspci | grep -E "VGA|3D"
      amdgpuBusId  = "PCI:5:0:0";
      nvidiaBusId  = "PCI:1:0:0";
    };
  };

  # Misc
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  services.fstrim.enable = true;          # weekly TRIM for the NVMe
  services.fwupd.enable = true;           # BIOS / firmware updates from LVFS
  services.power-profiles-daemon.enable = true; # power-saver / balanced / performance
  services.upower.enable = true;          # battery info for the shell/bar
}; 
}
