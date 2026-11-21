{ self, inputs, ... }: {
  flake.homeManagerModules.ordis = { config, pkgs, lib, ... }: {
    options.services.ordis = {
      enable = lib.mkEnableOption "Enable ordis GUI client";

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
    };

    config = lib.mkIf config.services.ordis.enable {
      home.packages = [ pkgs.ordis ];

      # niri keybind via xdg.configFile
      xdg.configFile."niri/ordis-bind.kdl".text = ''
        Mod+A hotkey-overlay-title="Desktop AI" {
          spawn "ordis";
        }
      '';
    };
  };
}