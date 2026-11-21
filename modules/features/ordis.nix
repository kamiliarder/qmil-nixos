{ self, inputs, ... }: {
  flake.nixosModules.ordis = { config, pkgs, lib, ... }:
    let
      # Inline ordis-core package so we don't depend on flake outputs/overlays
      ordis-core = pkgs.writeShellApplication {
        name = "ordis-core";
        runtimeInputs = [ pkgs.python3.withPackages (ps: [ ps.httpx ]) ];
        text = ''
          exec ${pkgs.python3.withPackages (ps: [ ps.httpx ])}/bin/python /home/qmil/Projects/assist/ordis-core "$@"
        '';
      };
    in
    {
      options.services.ordis = {
        enable = lib.mkEnableOption "Enable ordis AI assistant core daemon";

        apiKeyFile = lib.mkOption {
          type = lib.types.str;
          description = ''
            Path to the API key file (sops-nix/agenix).
            Example: /run/keys/ordis-api-key
          '';
          default = "/run/keys/ordis-api-key";
        };

        cssFile = lib.mkOption {
          type = lib.types.str;
          description = ''
            Path to user GTK CSS file (e.g. ~/.config/gtk-4.0/noctalia.css).
          '';
          default = "${config.home.homeDirectory}/.config/gtk-4.0/noctalia.css";
        };

        socketPath = lib.mkOption {
          type = lib.types.str;
          description = ''
            Unix socket path for ordis-core to listen on.
            The GUI client connects here via the socket API.
          '';
          default = "${config.home.homeDirectory}/.config/ordis/control.sock";
        };
      };

      config = lib.mkIf config.services.ordis.enable {
        systemd.user.services.ordis-core = {
          description = "ordis AI core daemon";
          wantedBy = ["default.target"];
          serviceConfig = {
            ExecStart = "${ordis-core}/bin/ordis-core";
            Environment = [
              "ORDIS_API_KEY_FILE=${config.services.ordis.apiKeyFile}"
              "ORDIS_CSS_FILE=${config.services.ordis.cssFile}"
              "ORDIS_SOCKET_PATH=${config.services.ordis.socketPath}"
            ];
            Restart = "on-failure";
            RestartSec = 5;
          };
        };
      };
    };
}
