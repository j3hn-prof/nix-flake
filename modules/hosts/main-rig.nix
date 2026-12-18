{
  inputs,
  self,
  ...
}:
{
  flake.nixosConfigurations.main-rig = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      inputs.determinate.nixosModules.default

      self.nixosModules.main-rig-config
      self.nixosModules.cli-utils
      self.nixosModules.pi
      self.nixosModules.docker
      self.nixosModules.niri
      self.nixosModules.ghostty
      self.nixosModules.helix
      self.nixosModules.artcraft
      self.nixosModules.rex
      self.nixosModules.browser
      self.nixosModules.nixtow
      self.nixosModules.vesktop
      self.nixosModules.steam
      self.nixosModules.minecraft
      self.nixosModules.razer
    ];
  };

  flake.nixosModules.main-rig-config = { pkgs, ... }: {
    imports = [
      ./_main-rig-hardware-configuration.nix
    ];

    nixpkgs.config.allowUnfree = true;

    nix.settings = {
      extra-substituters = [
        "https://install.determinate.systems"
        "https://ghostty.cachix.org"
        "https://noctalia.cachix.org"
        "https://artcraft.cachix.org"
        "https://pi.cachix.org"
        "https://nix-community.cachix.org"
      ];
      extra-trusted-public-keys = [
        "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM="
        "ghostty.cachix.org-1:QB389yTa6gTyneehvqG58y0WnHjQOqgnA+wBnpWWxns="
        "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        "artcraft.cachix.org-1:DVvueuBTTIU1ZMP8eNCGTr1oYvCfBik3uGicXhM0dXs="
        "pi.cachix.org-1:lGeoGJaZ5ZDabuRzkcD5EBTNnDM4HJ1vqeOxlWk1Flk="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
    };

    nixtow.configDir = "/home/j3hn/.config/nix/dots";

    # Use the systemd-boot EFI boot loader.
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
    boot.kernelPackages = pkgs.linuxPackages_latest;
    boot.initrd.kernelModules = [ "amdgpu" ];
    boot.kernelParams = [
      "amdgpu.dcdebugmask=0x10"
    ];

    networking.hostName = "main-rig";
    networking.networkmanager.enable = true;

    hardware.bluetooth.enable = true;

    services.pulseaudio.enable = false;
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };

    time.timeZone = "America/New_York";

    users.users.j3hn = {
      isNormalUser = true;
      description = "John Rossi";
      extraGroups = [
        "wheel"
        "networkmanager"
      ];
    };

    # Enable Nix Flakes
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    # Preserve sparky's original state version when migrating.
    system.stateVersion = "25.05";
  };
}
