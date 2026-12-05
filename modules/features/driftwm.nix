{ self, inputs, ... }: {
  flake.nixosModules.driftwm = {
    imports = [ inputs.driftwm.nixosModule.default ];
    programs.driftwm.enable = true;
  };
}
