{inputs, ...}: {
  flake.nixosModules.browser = {pkgs, ...}: let
    system = pkgs.stdenv.hostPlatform.system;
  in {
    environment.systemPackages = [
      # Chromium
      inputs.helium-browser.packages.${system}.default
      # Firefox
      pkgs.librewolf
    ];
  };
}
