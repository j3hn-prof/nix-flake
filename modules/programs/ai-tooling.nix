{ inputs, self, ... }: {
  flake.nixosModules.ai-tooling = { pkgs, ... }:
    let
      piExtensions = self.packages.${pkgs.stdenv.hostPlatform.system}.pi-extensions;
      pi = inputs.pi.lib.mkCodingAgent {
        inherit pkgs;
        modules = [{
          pi.coding-agent = {
            package = inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.coding-agent-bun;
            extraArgs = [ "-c" ];
            environment.PI_SKIP_VERSION_CHECK.value = "1";
            settings = {
              defaultTools = [ "+codemode" ];
              # Extensions are bundled into the Nix store from `self.packages.${system}.pi-extensions`
              # To add a new extension:
              #   1. Add it to package.json (same dir as the pi-extensions package).
              #   2. Run `nix run .#update-pi-extensions`
              #   3. Add the package name (e.g. "@scope/name") to the list below
              # To update versions, bump package.json and repeat step 2.
              packages = map (name: "${piExtensions}/lib/node_modules/${name}") [
                "@narumitw/pi-usage"
              ];
            };
          };
        }];
      };
    in {
      environment.systemPackages = [
        pi.package
        pkgs.wl-clipboard
      ];
    };
}
