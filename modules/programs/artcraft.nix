{inputs, ...}: {
  flake.nixosModules.artcraft = {pkgs, ...}: {
    imports = [inputs.artcraft.nixosModules.default];
    programs.artcraft = {
      enable = true;
      apps = ["wordcraft" "pdfcraft"];
    };
    fonts.packages = [
      pkgs.liberation_ttf
    ];
  };
}
