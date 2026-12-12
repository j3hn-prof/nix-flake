{ inputs, ... }: {
  flake.nixosModules.ai-tooling = { pkgs, ... }:
    let
      pi = inputs.pi.lib.mkCodingAgent {
        inherit pkgs;
        modules = [{
          pi.coding-agent = {
            package = inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.coding-agent-bun;
            extraArgs = [ "-c" ];
            environment.PI_SKIP_VERSION_CHECK.value = "1";
            settings = {
              defaultTools = [ "+codemode" ];
              packages = [ "npm:@narumitw/pi-usage@0.71.1" ];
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
