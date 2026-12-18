{
  inputs,
  self,
  ...
}: {
  flake.nixosModules.ai-tooling = {pkgs, ...}: {
    environment.systemPackages = [
      self.packages.${pkgs.stdenv.hostPlatform.system}.pi
      pkgs.wl-clipboard
    ];
  };

  systems = [
    "x86_64-linux"
    "aarch64-linux"
    "aarch64-darwin"
  ];

  perSystem = {
    system,
    pkgs,
    ...
  }: let
    piExtensions = self.packages.${system}.pi-extensions;

    piBun = inputs.pi.packages.${system}.coding-agent-bun;

    bunAsPi = pkgs.linkFarm "bun-as-pi" {
      "bin/pi" = "${pkgs.bun}/bin/bun";
    };

    # Symlink Bun as `pi` so tooling can detect its use, a la Rexia.
    piPackage = piBun.overrideAttrs (old: {
      postInstall =
        (old.postInstall or "")
        + ''
          substituteInPlace "$out/bin/pi" \
            --replace-fail "${pkgs.bun}/bin/bun" "${bunAsPi}/bin/pi"
        '';
    });

    pi = inputs.pi.lib.mkCodingAgent {
      inherit pkgs;
      modules = [
        {
          pi.coding-agent = {
            package = piPackage;
            rules = ./APPEND_SYSTEM.md;
            extraArgs = ["-c"];
            environment.PI_SKIP_VERSION_CHECK.value = "1";
            settings = {
              defaultTools = ["+codemode"];
              codemode.mode = "only";
              # Extensions are bundled into the Nix store from `self.packages.${system}.pi-extensions`
              # To add a new extension:
              #   1. Add it to package.json (same dir as the pi-extensions package).
              #   2. Run `nix run .#update-pi-extensions`
              #   3. Add the package name (e.g. "@scope/name") to the list below
              # To update versions, bump package.json and repeat step 2.
              packages =
                map
                (name: "${piExtensions}/lib/node_modules/${name}")
                ["@narumitw/pi-usage"];
            };
          };
        }
      ];
    };
  in {
    packages.pi = pi.package;
  };
}
