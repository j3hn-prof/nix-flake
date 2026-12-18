{ ... }: {
  flake.nixosModules.minecraft = { pkgs, ... }: {
    environment.systemPackages = [
      (pkgs.prismlauncher.override {
        # Add binary required by some mods
        additionalPrograms = [ pkgs.ffmpeg ];

        # Java runtimes available to Prism Launcher
        jdks = [
          pkgs.graalvmPackages.graalvm-ce
          pkgs.openjdk8
        ];
      })
    ];

    networking.firewall = {
      allowedTCPPorts = [ 25565 ];
      allowedUDPPorts = [ 25565 ];
    };
  };
}
