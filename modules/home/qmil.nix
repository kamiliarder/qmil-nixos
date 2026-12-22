{ self, inputs, ... }: {
  flake.nixosModules.qmilHome = { config, pkgs, ... }: {
    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      users.qmil = { config, pkgs, ... }: {
        home.stateVersion = "26.05";

        home.file.".config/nvim".source =
          config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos/modules/home/nvim";

        home.packages = [
          pkgs.dbeaver-bin
          pkgs.ripgrep
          pkgs.fd
          pkgs.unzip
          pkgs.tree-sitter
          pkgs.wl-clipboard
          pkgs.cliphist
          pkgs.playerctl
          pkgs.mpvpaper
          pkgs.nautilus

          (pkgs.writeShellScriptBin "obs" ''
            export LD_LIBRARY_PATH=/run/opengl-driver/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
            exec ${pkgs.obs-studio}/bin/obs "$@"
          '')

          pkgs.nodejs
          pkgs.opencode
          inputs.ordis.packages.${pkgs.system}.ordis
          pkgs.nodejs_24
        ];

        home.pointerCursor = {
          enable = true;
          gtk.enable = true;
          x11.enable = true;
          package = pkgs.adwaita-icon-theme;
          name = "Adwaita";
          size = 10;
        };

        xdg.configFile."niri/config.kdl".source = ./niri-config.kdl;
        xdg.configFile."foot/foot.ini".source = ./foot.ini;

        programs.foot.enable = true;
        programs.fish = {
          enable = true;
          shellAliases = {
            ll = "ls -la";
            cl = "clear";
          };
          shellInit = ''
            set -g fish_greeting ""
            direnv hook fish | source
          '';
        };

        programs.nixcord = {
          enable = true;
          discord.vencord.enable = true;
          config.plugins.hideMedia.enable = true;
        };

        imports = [
          inputs.spicetify-nix.homeManagerModules.default
          inputs.driftwm.homeManagerModules.default
          inputs.nixcord.homeModules.nixcord
        ];

        wayland.windowManager.driftwm.enable = true;
        xdg.configFile."driftwm/config.toml".source = ./driftwm-config.toml;
        xdg.configFile."xdg-desktop-portal-wlr/config".text = ''
          [screencast]
          chooser_type=dmenu
          chooser_cmd=mew -l 4 -p "which screen"
        '';

        programs.spicetify =
          let
            spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
          in
            {
            enable = true;

            enabledExtensions = with spicePkgs.extensions; [
              adblock
              keyboardShortcut
            ];

            theme = spicePkgs.themes.dreary;
            colorScheme = "BIB";
            };
      };
    };
    home-manager.backupFileExtension = "backup";


  };
}
