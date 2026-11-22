{ self, inputs, ... }: {
  flake.nixosModules.ordis = { config, lib, pkgs, ... }:
    let
      cfg = config.services.ordis;
      ordisPkgs = inputs.ordis.packages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      options.services.ordis = {
        enable = lib.mkEnableOption "the ordis AI assistant core daemon";
        apiKeyFile = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = "File holding the API key (e.g. an agenix secret path).";
        };
        extraPath = lib.mkOption {
          type = with lib.types; listOf (oneOf [ package str ]);
          default = [ ];
          example = [ "/etc/profiles/per-user/alice" ];
          description = ''
            Extra directories (their bin/ is used) on the daemon's PATH. A user service does not
            inherit your shell's PATH, but the model's run_command tool needs your programs.
          '';
        };
      };

      config = lib.mkIf cfg.enable {
        # The socket is always there; systemd starts ordis-core on first use, so opening the GUI
        # never leaves you without a daemon and `systemctl --user stop ordis-core` really ends the
        # session (the next GUI start begins a fresh daemon).
        systemd.user.sockets.ordis-core = {
          description = "ordis control socket";
          wantedBy = [ "sockets.target" ];
          listenStreams = [ "%t/ordis/control.sock" ];
          socketConfig = {
            SocketMode = "0600";
            DirectoryMode = "0700";
          };
        };

        systemd.user.services.ordis-core = {
          description = "ordis AI core daemon";
          requires = [ "ordis-core.socket" ];
          after = [ "ordis-core.socket" "graphical-session.target" ];
          partOf = [ "graphical-session.target" ];
          environment = lib.optionalAttrs (cfg.apiKeyFile != null) {
            ORDIS_API_KEY_FILE = cfg.apiKeyFile;
          };
          path = [ "/run/current-system/sw" ] ++ cfg.extraPath;
          serviceConfig = {
            ExecStart = "${ordisPkgs.ordis-core}/bin/ordis-core";
            Restart = "on-failure";
            RestartSec = 5;
            # cancelling a turn closes the model connection; give it a moment on stop
            TimeoutStopSec = 10;
          };
        };
      };
    };
}
