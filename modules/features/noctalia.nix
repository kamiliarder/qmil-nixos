{ self, inputs, ... }: {
  flake.nixosModules.noctalia = { pkgs, ...}: {
    imports = [
      inputs.noctalia.nixosModules.default
    ];

    programs.noctalia = {
      enable = true;

      recommendedServices.enable = true;
    };

    services.udisks2.enable = true;

    environment.systemPackages = [
      pkgs.wl-mirror
      pkgs.udiskie
    ];
  };
}

