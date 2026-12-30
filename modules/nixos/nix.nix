{
  config,
  lib,
  pkgs,
  ...
}:
let
  # Binary caches proxied by ncro. Keep URLs and keys in one place so ncro's
  # upstream routing and Nix's trusted keys stay in sync.
  caches = {
    nixos = {
      url = "https://cache.nixos.org";
      public_key = "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY=";
    };
    nix-community = {
      url = "https://nix-community.cachix.org";
      public_key = "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs=";
    };
    hyprland = {
      url = "https://hyprland.cachix.org";
      public_key = "hyprland.cachix.org-1:G7vB76S94yH3766xZ1tTcs0H6Qh4/7i5v4u1tA1+39Y=";
    };
    numtide = {
      url = "https://numtide.cachix.org";
      public_key = "numtide.cachix.org-1:2ps1kLBUWjxIneOy1Ik6cQjb41X0iXVXeHigGmycPPE=";
    };
    vicinae = {
      url = "https://vicinae.cachix.org";
      public_key = "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc=";
    };
    strata = {
      url = "https://strata.cachix.org";
      public_key = "strata.cachix.org-1:XQpDy5O4pFmh+obrlLbSOyYdUetActO5nHEb6RjitJk=";
    };
    lantian = {
      url = "https://cache.lantian.pub/lantian";
      public_key = "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ=";
    };
  };

  # cache.nixos.org is required; specialized caches are optional so an outage
  # in one never blocks lookups for paths it does not carry.
  upstreams = [
    (caches.nixos // { priority = 10; })
    (caches.nix-community // { priority = 20; })
    (
      caches.hyprland
      // {
        priority = 30;
        on_unavailable = "skip";
      }
    )
    (
      caches.numtide
      // {
        priority = 30;
        on_unavailable = "skip";
      }
    )
    (
      caches.vicinae
      // {
        priority = 30;
        on_unavailable = "skip";
      }
    )
    (
      caches.strata
      // {
        priority = 30;
        on_unavailable = "skip";
      }
    )
    (
      caches.lantian
      // {
        priority = 30;
        on_unavailable = "skip";
      }
    )
  ];
in
lib.mkModule {
  globalConfig = config;
  name = "nixos.nix";
  description = "NixOS package manager subsystem";
  config = {
    nixpkgs.config.allowUnfree = true;
    nixpkgs.config.allowBroken = true;
    # ncro races the configured caches over a local loopback proxy and caches
    # routing decisions in SQLite. Nix only talks to this one substituter.
    services.ncro = {
      enable = true;
      package = pkgs.ncro;
      port = 8081;
      # Keys are managed explicitly below to avoid duplicate nix.conf entries.
      addUpstreamPublicKeys = false;
      settings = {
        inherit upstreams;
        fallback_cache = caches.nixos // {
          enabled = true;
        };
        cache = {
          ttl = "2h";
          negative_ttl = "10m";
        };
      };
    };
    nix = {
      channel.enable = false;
      extraOptions = "warn-dirty = false";
      optimise.automatic = true;
      settings = {
        download-buffer-size = 262144000;
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        substituters = [ "http://127.0.0.1:8081" ];
        trusted-public-keys = map (cache: cache.public_key) (lib.attrValues caches);
        trusted-users = [
          "root"
          "@wheel"
        ];
        builders-use-substitutes = true;
        max-jobs = "auto";
        cores = 0;
        fallback = true;
        connect-timeout = 60;
        stalled-download-timeout = 300;
      };
      gc = {
        automatic = true;
        persistent = true;
        dates = "weekly";
        options = "--delete-older-than 3d";
      };
    };
    zramSwap = {
      enable = true;
      priority = 100;
    };
  };
}
