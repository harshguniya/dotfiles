{
  description = "NixOS from Scratch";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.11";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware.url = "github:oxodx/nixos-hardware";
    nixcord.url = "github:kaylorben/nixcord";
    nix-nanobrew = {
      url = "github:kiyors/nix-nanobrew";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew = {
      url = "github:zhaofengli-wip/nix-homebrew";
      inputs.brew-src.url = "github:Homebrew/brew";
    };
    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };
    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    amane = {
      url = "github:MystiaFin/amane";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hex = {
      url = "github:anomalyco/hex";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    ncro = {
      url = "github:manic-systems/ncro";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Upstream-maintained packaging for the core Craft App Suite apps.
    # Studio, Launcher, and apps not yet carried by upstream stay in ./pkgs.
    artcraft = {
      url = "github:Devitek/artcraft-nixos";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Strata's flake carries the Home Manager module; the package itself is
    # built from the official prebuilt release in pkgs/strata.nix.
    strata.url = "github:lgse/strata";
    vicinae.url = "github:vicinaehq/vicinae";
    vicinae-extensions = {
      url = "github:vicinaehq/extensions";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    betterfox = {
      url = "github:yokoffing/Betterfox";
      flake = false;
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    determinate = {
      url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
    coffee = {
      url = "github:kiyors/coffee";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      disko,
      ...
    }@inputs:
    let
      # Initialize our custom library
      lib = import ./lib { inherit inputs; };

      # Define our hosts
      hosts = {
        leo = {
          isNixos = true;
          hostname = "leo";
          username = "harsh";
          system = lib.systems.x86_64-linux;
        };
        coffee = {
          isDarwin = true;
          hostname = "coffee";
          username = "grax";
          system = lib.systems.aarch64-darwin;
        };
      };

      # Generate all configurations
      configs = lib.mkConfigurations hosts;
    in
    {
      # Expose lib for use within the flake and by other flakes
      inherit lib;

      # Standard formatter for all supported systems
      formatter = lib.forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt);

      # Common overlays
      inherit (lib) overlays;

      # Automatically unpack generated configurations
      inherit (configs) nixosConfigurations darwinConfigurations homeConfigurations;
    };
}
