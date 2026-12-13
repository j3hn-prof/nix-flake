{ inputs, ... }: {
  flake.nixosModules.rex = { pkgs, ... }:
    let
      rexia = inputs.rexia.packages.${pkgs.stdenv.hostPlatform.system}.default;

      # Wrap Rexia to install the custom desktop icon.
      rexiaWithIcon = pkgs.symlinkJoin {
        name = "rexia-${rexia.version}";
        paths = [ rexia ];
        nativeBuildInputs = [ pkgs.imagemagick ];
        postBuild = ''
          rm -f $out/share/icons/hicolor/scalable/apps/dev.hackr.rexia.svg
          mkdir -p $out/share/icons/hicolor/512x512/apps
          magick ${./rex-icon.png} -resize 512x512 -depth 8 \
            $out/share/icons/hicolor/512x512/apps/dev.hackr.rexia.png
        '';
      };
    in {
      imports = [ inputs.rex.nixosModules.default ];

      services.rex = {
        enable = true;
        # Start the shared Rex server at boot rather than on first connection.
        socketActivation = false;
      };

      # Allow connecting to the shared Rex server (/run/rex/server.sock).
      users.users.j3hn.extraGroups = [ "rex" ];

      environment.systemPackages = [ rexiaWithIcon ];
    };
}
