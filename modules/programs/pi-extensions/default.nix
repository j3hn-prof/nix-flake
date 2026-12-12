{ self, ... }: {
  systems = [
    "x86_64-linux"
    "aarch64-linux"
    "aarch64-darwin"
  ];

  perSystem = { pkgs, ... }: {
    packages.pi-extensions = pkgs.buildNpmPackage {
      pname = "pi-extensions";
      version = "1.0.0";
      src = ./.;

      npmDepsHash = "sha256-RrQxEpOkQfbwxjiPmiOk/eRyKbD31at5AKcdSeJaNXk=";

      # npm registry tarballs are already built at publish time.
      dontBuild = true;
      npmFlags = [ "--legacy-peer-deps" ];
      npmRebuildFlags = [ "--ignore-scripts" ];
      dontNpmInstall = true;

      # Expose the installed packages as $out/lib/node_modules/<pkg>.
      installPhase = ''
        runHook preInstall
        mkdir -p $out/lib
        cp -r node_modules $out/lib/node_modules
        rm -f $out/lib/node_modules/.package-lock.json
        runHook postInstall
      '';
    };

    apps.update-pi-extensions =
      let
        # Directory of this module relative to the flake root (empty if it is its own flake root), so the folder can be moved freely.
        relDir = pkgs.lib.removePrefix "${self.outPath}/" (builtins.toString ./.);
        relSuffix = pkgs.lib.optionalString (relDir != "") "/${relDir}";
      in {
        type = "app";
        program = pkgs.lib.getExe (pkgs.writeShellApplication {
          name = "update-pi-extensions";
          runtimeInputs = [
            pkgs.coreutils
            pkgs.git
            pkgs.gnugrep
            pkgs.gnused
            pkgs.nix
            pkgs.nodejs
          ];
          text = builtins.replaceStrings [ "@relDir@" ] [ relSuffix ] (
            builtins.readFile ./update.sh
          );
        });
      };
  };
}
