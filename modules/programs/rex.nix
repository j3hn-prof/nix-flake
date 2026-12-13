{ inputs, ... }: {
  flake.nixosModules.rex = { pkgs, ... }: {
    imports = [ inputs.rex.nixosModules.default ];

    services.rex = {
      enable = true;
      # Start the shared Rex server at boot rather than on first connection.
      socketActivation = false;
    };

    # Allow connecting to the shared Rex server (/run/rex/server.sock).
    users.users.j3hn.extraGroups = [ "rex" ];

    environment.systemPackages = [
      inputs.rexia.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };
}
