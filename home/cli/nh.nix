{
  myLib,
  config,
  pkgs,
  lib,
  ...
}:
myLib.mkHomeModule {
  globalConfig = config;
  name = "cli.nh";
  description = "nh Nix helper tools";
  enableDefault = config.cli.enable or false;
  config = {
    programs.nh = {
      enable = true;
      clean = {
        # Deterministic Nix garbage collection retention is configured in the
        # system NixOS module.
        enable = !pkgs.stdenv.hostPlatform.isDarwin;
      };
      # `path:` avoids Nix/libgit2 trying to parse this repo's SHA-256 Git
      # object format, which fails with `unknown object format 'sha256'`.
      flake = "path:${config.home.homeDirectory}/dotfiles";
    };
  };
}
