{ inputs, ... }: {
  flake.nixosModules.ai-tooling = { pkgs, ... }:
    let
      pi = inputs.pi.lib.mkCodingAgent {
        inherit pkgs;
        modules = [{
          pi.coding-agent = {
            package = inputs.pi.packages.${pkgs.system}.coding-agent-bun;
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
