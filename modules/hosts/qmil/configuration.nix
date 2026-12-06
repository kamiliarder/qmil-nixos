{self, inputs, ...}: {

flake.nixosModules.qmilConfiguration = { config, pkgs, lib, ... }:

{
  imports = [
    self.nixosModules.qmilHardware
    self.nixosModules.niri
    self.nixosModules.noctalia
    self.nixosModules.qmilHome
    self.nixosModules.ordis
    self.nixosModules.driftwm
    inputs.home-manager.nixosModules.home-manager
    inputs.agenix.nixosModules.default
  ];

  # Bootloader

  boot = {
        loader = {
          systemd-boot.enable = true;
          efi.canTouchEfiVariables = true;
        };
        kernelPackages = pkgs.linuxPackages_latest;

        plymouth = {
          enable = true;
          themePackages = [ inputs.evangelion-ui.packages.${pkgs.system}.evangelion-ui ];
          theme = "evangelion-ui";
        };

        initrd = {
          systemd.enable = true;
          # kernelModules = [ "amdgpu" "nvidia" "nvidia_modeset" "nvidia_uvm" "nvidia_drm" ];
        };

        consoleLogLevel = 3;

        initrd.verbose = false;

        kernelParams = [
          "quiet"
          "splash"
          "rd.udev.log_level=3"
          "rd.systemd.show_status=auto"
          "nvidia.NVreg_PreserveMemory=1"
          "amdgpu.runpm=1"
          "amdgpu.aspm=1"
          "pcie_aspm=force"
        ];

        loader.timeout = 5;

        supportedFilesystems = ["ntfs"];
      };

      fileSystems."/mnt/seagate" = {
      device = "/dev/disk/by-uuid/4E21-0000";
      fsType = "exfat";
      options = [ "defaults" "nofail" ]; # "nofail" prevents boot failures if the drive is unplugged
};


  # Enable flake
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  networking.hostName = "nixos";
  networking.enableIPv6 = false;
  networking.networkmanager = {
    enable = true;
    wifi.powersave = false;

    settings = {
          connection = {
            "ipv6.method" = "ignore";
          };
        };
  };

  time.timeZone = "Asia/Makassar";
  i18n.defaultLocale = "en_US.UTF-8";

  # trusted users
  nix.settings.trusted-users = [ "root" "qmil" ];

  # Desktop
  services.displayManager.gdm.enable = true;
  # services.desktopManager.gnome.enable = true;
  # services.xserver.xkb = {
  #   layout = "us";
  #   variant = "";
  # };
  # environment.variables = {
  #   XCURSOR_THEME = "Adwaita";
  #   XCURSOR_SIZE = "10";
  #   };

  services.printing.enable = true;

  # Audio (pipewire)
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.cloudflare-warp.enable = true;

  services.openssh.enable = true;

  age.identityPaths = [ "/home/qmil/.ssh/id_ed25519" ];

  age.secrets."ordis-api-key" = {
    file = ../../../secrets/ordis-api-key.age;
    owner = "qmil";
    mode = "0400";
  };

  services.ordis = {
    enable = true;
    apiKeyFile = config.age.secrets."ordis-api-key".path;
    extraPath = [ "/etc/profiles/per-user/qmil" ];
  };

  services.mysql = {
    enable = true;
    package = pkgs.mysql84;
  };
  systemd.services = {
    mysql.wantedBy = lib.mkForce [ ]; 
    cloudflare-warp.wantedBy = lib.mkForce[];
    };

  users.users."qmil" = {
    isNormalUser = true;
    description = "qmil";
    extraGroups = [ "networkmanager" "wheel" ];
    shell = pkgs.fish;
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };
  programs.fish.enable = true;

  programs.direnv = {
  enable = true;
  nix-direnv.enable = true;
  };


  programs.firefox.enable = true;

  programs.nix-ld = {
        enable = true;

        libraries = with pkgs; [
          stdenv.cc.cc
        ];
      };

  nixpkgs.config.allowUnfree = true;

  services.flatpak.enable = true;

  services.tailscale = {
        enable = true;
      };

  systemd.services.flatpak-repo = {
    wantedBy = [ "multi-user.target" ];
    path = [ pkgs.flatpak ];
    script = ''
      flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    '';
  };


  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    btop
    foot
    fastfetch
    spotify
    lazygit
    cava
    cloudflare-warp
    bruno
    nwg-displays
    obsidian
    mpv
    nwg-look
    adw-gtk3
    ];

  system.stateVersion = "26.05";

  fonts = {
    packages = with pkgs; [
      nerd-fonts._3270
      nerd-fonts.iosevka
      nerd-fonts.jetbrains-mono
      nerd-fonts.go-mono
    ];

    fontconfig.enable = true;

      };
};
}
