{ self, inputs, ... }: {
  flake.nixosModules.ordis = { config, pkgs, lib, inputs, ... }: {
    options.services.ordis = {
      enable = lib.mkEnableOption "Enable ordis AI assistant (core + GUI)";

      apiKeyFile = lib.mkOption {
        type = lib.types.str;
        description = "Path to API key file (from agenix)";
        default = config.age.secrets."ordis-api-key".path;
      };

      cssFile = lib.mkOption {
        type = lib.types.str;
        description = "Path to user GTK CSS file";
        default = "${config.home.homeDirectory}/.config/gtk-4.0/noctalia.css";
      };

      socketPath = lib.mkOption {
        type = lib.types.str;
        description = "Unix socket path for ordis-core";
        default = "${config.home.homeDirectory}/.config/ordis/control.sock";
      };
    };

    config = lib.mkIf config.services.ordis.enable {
      systemd.user.services.ordis-core = {
        description = "ordis AI core daemon";
        wantedBy = ["default.target"];
        serviceConfig = {
          ExecStart = "${inputs.ordis.packages.${pkgs.system}.ordis-core}/bin/ordis-core";
          Environment = [
            "ORDIS_API_KEY_FILE=${config.services.ordis.apiKeyFile}"
            "ORDIS_CSS_FILE=${config.services.ordis.cssFile}"
            "ORDIS_SOCKET_PATH=${config.services.ordis.socketPath}"
          ];
          Restart = "on-failure";
          RestartSec = 5;
        };
      };

      home-manager.users.qmil = {
        home.packages = [ inputs.ordis.packages.${pkgs.system}.ordis ];

        xdg.configFile."niri/ordis-bind.kdl".text = ''
          Mod+A hotkey-overlay-title="Desktop AI" {
            spawn "ordis";
          }
        '';
      };
    };
  };
}
