{
  inputs,
  self,
  ...
}: {
  flake.nixosConfigurations.macbook-pro = inputs.nixpkgs.lib.nixosSystem {
    modules = [
      inputs.determinate.nixosModules.default

      self.nixosModules.macbook-pro-config
      self.nixosModules.cli-utils
      self.nixosModules.ai-tooling
      self.nixosModules.docker
      self.nixosModules.niri
      self.nixosModules.ghostty
      self.nixosModules.helix
      self.nixosModules.artcraft
      self.nixosModules.rex
      self.nixosModules.browser
      self.nixosModules.nixtow
      self.nixosModules.vesktop
    ];
  };

  flake.nixosModules.macbook-pro-config = {pkgs, ...}: {
    imports = [
      inputs.nixos-apple-silicon.nixosModules.default
      ./_macbook-pro-hardware-configuration.nix
    ];

    nix.settings = {
      extra-substituters = [
        "https://nixos-apple-silicon.cachix.org"
        "https://pi.cachix.org"
        "https://nix-community.cachix.org"
      ];
      extra-trusted-public-keys = [
        "nixos-apple-silicon.cachix.org-1:8psDu5SA5dAD7qA0zMy5UT292TxeEPzIz8VVEr2Js20="
        "pi.cachix.org-1:lGeoGJaZ5ZDabuRzkcD5EBTNnDM4HJ1vqeOxlWk1Flk="
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      ];
    };

    nixtow.configDir = "/home/j3hn/.config/nix/dots";

    hardware.asahi.enable = true;
    hardware.asahi.peripheralFirmwareDirectory = /boot/vendorfw;

    # Use the systemd-boot EFI boot loader.
    boot.loader.systemd-boot.enable = true;
    boot.loader.efi.canTouchEfiVariables = true;
    boot.kernelParams = [
      "quiet"
      "splash"
      "loglevel=3"
    ];

    networking.hostName = "macbook-pro"; # Define your hostname.

    networking.wireless.iwd.settings = {
      IPv6 = {
        Enabled = true;
      };
      Settings = {
        AutoConnect = true;
      };
    };
    networking.wireless.iwd.enable = true;
    networking.networkmanager.wifi.backend = "iwd";

    time.timeZone = "America/New_York";

    users.users.j3hn = {
      isNormalUser = true;
      extraGroups = ["wheel" "dialout"]; # Enable ‘sudo’ for the user.
    };

    environment.systemPackages = [
      # TODO: Move to sub-flake
      pkgs.mpv
      pkgs.aria2
    ];

    # Enable Nix Flakes
    nix.settings.experimental-features = [
      "nix-command"
      "flakes"
    ];

    # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
    # and migrated your data accordingly.
    system.stateVersion = "25.11";
  };
}
