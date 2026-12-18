{ ... }: {
  flake.nixosModules.razer = { pkgs, ... }: {
    hardware.openrazer.enable = true;
    users.users.j3hn.extraGroups = [ "openrazer" ];

    environment.systemPackages = [
      pkgs.openrazer-daemon
    ];
  };
}
