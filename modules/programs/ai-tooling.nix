{ inputs, ... }: {
  flake.nixosModules.ai-tooling = { pkgs, ... }:
    let
      pi = inputs.pi.lib.mkCodingAgent {
        inherit pkgs;
        modules = [{
          pi.coding-agent = {
            package = inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.coding-agent-bun;
            environment.PI_SKIP_VERSION_CHECK.value = "1";
            settings.defaultTools = [ "+codemode" ];
            # rules = ''Be concise.'';
            # skills = [ ./skills/my-skill ];
            # extraArgs = [ "--provider" "openai" "--model" "gpt-5" ];
          };
        }];
      };
    in {
      environment.systemPackages = [
        pi.package
      ];
    };
}
