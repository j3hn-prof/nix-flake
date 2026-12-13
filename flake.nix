{
  description = "j3hn's personal Nix flake";

  inputs = {
    # Stable pin for Nixpkgs
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-26.11";
    # Determinate Nix
    determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
    # Unsable pin of Apple Silicon NixOS Module for modern support
    nixos-apple-silicon.url = "github:nix-community/nixos-apple-silicon";

    # Dendritic Pattern Utils
    # Flake-Parts for modularization
    flake-parts.url = "github:hercules-ci/flake-parts";
    # Recursive import tree helper
    import-tree.url = "github:denful/import-tree";

    # Application specific flakes
    # Ghostty upstream
    ghostty.url = "github:ghostty-org/ghostty";
    # Noctalia
    noctalia.url = "github:noctalia-dev/noctalia";
    # Pi
    pi.url = "github:lukasl-dev/pi.nix";
    pi.inputs.nixpkgs.follows = "nixpkgs";
    # ArtCraft
    artcraft.url = "github:ejb1123/artcraft-nix";
    artcraft.inputs.nixpkgs.follows = "nixpkgs";
    # Rex
    rex.url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
    rex.inputs.nixpkgs.follows = "nixpkgs";
    # Rexia
    rexia.url = "github:hackrdotsh/rexia";
    # Helium Browser
    helium-browser.url = "github:schembriaiden/helium-browser-nix-flake";
    helium-browser.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = inputs @ {...}: let
    inherit (inputs) import-tree flake-parts;
    mkFlake = flake-parts.lib.mkFlake {inherit inputs;};
  in
    mkFlake (import-tree ./modules);
}
