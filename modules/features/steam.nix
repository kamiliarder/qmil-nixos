
{ self, inputs, ... }:

{
  flake.nixosModules.steam = { config, lib, pkgs, ... }:
    let
      cfg = config.qmil.steam;
    in
    {
      options.qmil.steam = {
        enable = lib.mkEnableOption "Steam gaming";

        extraPackages = lib.mkOption {
          type = lib.types.listOf lib.types.package;
          default = with pkgs; [
            gamescope
            mangohud
          ];
          description = "Additional packages available system-wide.";
        };

        extraCompatPackages = lib.mkOption {
          type = lib.types.listOf lib.types.package;
          default = with pkgs; [
            proton-ge-bin
          ];
          description = "Additional Steam compatibility tools.";
        };

        gamescopeSession.enable =
          lib.mkEnableOption "Gamescope Steam session";

        protontricks.enable =
          lib.mkEnableOption "Protontricks";

        remotePlay.openFirewall =
          lib.mkEnableOption "Steam Remote Play firewall rules";
      };

      config = lib.mkIf cfg.enable {
        hardware.graphics = {
          enable = true;
          enable32Bit = true;
        };

        hardware.steam-hardware.enable = true;

        programs.steam = {
          enable = true;

          extraPackages = cfg.extraPackages;
          extraCompatPackages = cfg.extraCompatPackages;

          gamescopeSession.enable = cfg.gamescopeSession.enable;

          protontricks.enable = cfg.protontricks.enable;

          remotePlay.openFirewall = cfg.remotePlay.openFirewall;
        };

        programs.gamescope.enable =
          lib.mkIf cfg.gamescopeSession.enable true;

        environment.systemPackages = with pkgs; [
          protonup-qt
          goverlay
        ];
      };
    };
}
