{ inputs, ...}: {
  flake.nixosModules.ghostty = {pkgs, ...}:{
    environment.systemPackages = [
      inputs.ghostty.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
    fonts.packages = [
      # pkgs.terminus_font
      # pkgs.terminus_font_ttf
      pkgs.nerd-fonts.jetbrains-mono
      pkgs.cozette
    ];
  };
}
