{self, ...}: {
  flake.nixosModules.helix = {pkgs, ...}: {
    environment = {
      systemPackages = [self.packages.${pkgs.stdenv.hostPlatform.system}.helix];
      sessionVariables = {
        EDITOR = "hx";
      };
    };
  };

  systems = [
    "x86_64-linux"
    "aarch64-linux"
    "aarch64-darwin"
  ];
  perSystem = {pkgs, ...}: {
    packages.helix = pkgs.symlinkJoin {
      name = "hx";
      paths = [
        (pkgs.writeScriptBin "wrapper" ''
          #!${pkgs.bash}/bin/bash
          ${pkgs.helix}/bin/hx -c ${self.lib.getNixtowConfig "helix"} "$@"
        '')
        pkgs.helix
        pkgs.bash

        # Language Servers and Formaters
        pkgs.nil
        pkgs.nixfmt
        pkgs.clang-tools
        pkgs.typescript-language-server
      ];
      postBuild = ''
        mv $out/bin/wrapper $out/bin/hx
      '';
    };
  };
}
