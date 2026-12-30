{
  myLib,
  config,
  pkgs,
  lib,
  inputs,
  ...
}:
let
  cfg = config.desktop.artcraft;
  system = pkgs.stdenv.hostPlatform.system;
  # Core Craft apps come from github:Devitek/artcraft-nixos. Anything upstream
  # does not package yet is supplied by our local extras set.
  upstreamPackages = lib.removeAttrs (lib.attrByPath [ "packages" system ] { } inputs.artcraft) [
    "default"
  ];
  extraPackages = pkgs.artcraft-extras;
  productPackages = extraPackages // upstreamPackages;
  productIds = builtins.attrNames productPackages;
  # Catalog entries without a published Linux x86_64 release yet. Keep
  # toggles so the product list is complete, but fail evaluation clearly if
  # one is enabled before a release exists.
  missingProducts = {
    loopcraft = "LoopCraft";
    boxcraft = "BoxCraft";
    notecraft = "NoteCraft";
  };
  unavailableProducts = lib.filterAttrs (id: _: !(productPackages ? ${id})) missingProducts;
in
myLib.mkHomeModule {
  globalConfig = config;
  name = "desktop.artcraft";
  description = "ArtCraft Studio, Launcher, and selectable Craft App Suite products";

  options = {
    desktop.artcraft.studio.enable = myLib.mkBoolOpt true "Install ArtCraft Studio, the AI image and video workspace";
    desktop.artcraft.launcher.enable = myLib.mkBoolOpt true "Install ArtCraft Launcher, the Craft App Suite manager (including craft-ai-mcp)";
    desktop.artcraft.products = lib.mkOption {
      type = lib.types.submodule {
        options =
          lib.genAttrs productIds (id: {
            enable = myLib.mkBoolOpt false "Install ${productPackages.${id}.meta.description}";
          })
          // lib.genAttrs (builtins.attrNames unavailableProducts) (id: {
            enable = myLib.mkBoolOpt false "${unavailableProducts.${id}} (no Linux release published yet)";
          });
      };
      default = { };
      description = "Individual Craft App Suite products to install";
    };
  };

  config = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
    assertions = lib.mapAttrsToList (id: name: {
      assertion = !cfg.products.${id}.enable;
      message = "${name} has no published Linux x86_64 release yet; disable desktop.artcraft.products.${id}.enable.";
    }) unavailableProducts;

    home.packages =
      lib.optional cfg.studio.enable pkgs.artcraft
      ++ lib.optional cfg.launcher.enable pkgs.artcraft-launcher
      ++ lib.concatMap (id: lib.optional cfg.products.${id}.enable productPackages.${id}) productIds;
  };
}
