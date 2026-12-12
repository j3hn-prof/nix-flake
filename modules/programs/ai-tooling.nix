{ inputs, ... }: {
  flake.nixosModules.ai-tooling = { pkgs, ... }:
    let
      pi = inputs.pi.lib.mkCodingAgent {
        inherit pkgs;
        modules = [{
          pi.coding-agent = {
            package = inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.coding-agent-bun;
            environment.PI_SKIP_VERSION_CHECK.value = "1";
            settings = {
              defaultTools = [ "+codemode" ];
              packages = [ "npm:@hk_net/pi-usage-bars@0.8.0" ];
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
