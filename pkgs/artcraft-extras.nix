{ pkgs }:
let
  inherit (pkgs) lib;
  mkCraftApp = pkgs.callPackage ./craft-app.nix { };

  # Apps not carried by github:Devitek/artcraft-nixos yet. Most Craft products
  # come from that flake input; only these extras are packaged locally.
  # Versions, URLs and SHA-256 hashes come from ArtCraft's signed catalog:
  # https://getartcraft.com/launcher-catalog.toml
  catalog = {
    anicraft = {
      id = "anicraft";
      name = "AniCraft";
      version = "0.3.0";
      url = "https://github.com/storytold/anicraft/releases/download/v0.3.0/anicraft-0.3.0-linux-x86_64.tar.gz";
      hash = "sha256-yDt4wSk783kgrv6L3KREPPHVP+xFBJmHL8f+UkPrEU0=";
      description = "AniCraft: 2D vector animation";
    };
    texturecraft = {
      id = "texturecraft";
      name = "TextureCraft";
      version = "0.7.4";
      url = "https://github.com/storytold/texturecraft/releases/download/v0.7.4/texturecraft-0.7.4-linux-x86_64.tar.gz";
      hash = "sha256-enx7/bWs1DK/mO+AWblYcA5apfpoYKImrCkCEn9GwzI=";
      description = "TextureCraft: 3D texture painting";
    };
    materialcraft = {
      id = "materialcraft";
      name = "MaterialCraft";
      version = "0.5.0";
      url = "https://github.com/storytold/materialcraft/releases/download/v0.5.0/materialcraft-0.5.0-linux-x86_64.tar.gz";
      hash = "sha256-96Ptx0n7ZQ4FBNclYBnZ9U+59ia0IPKclLj4Il/wPzk=";
      description = "MaterialCraft: procedural material design";
    };
    stencilcraft = {
      id = "stencilcraft";
      name = "StencilCraft";
      version = "0.1.1";
      url = "https://github.com/storytold/stencilcraft/releases/download/v0.1.1/stencilcraft-0.1.1-linux-x86_64.tar.gz";
      hash = "sha256-SqmU+Ndn8mIbUANdEo+tnUJLAJRbFZHiEyE2RB1gTTY=";
      description = "StencilCraft: vinyl, stencil and laser cut studio";
    };
    solidcraft = {
      id = "solidcraft";
      name = "SolidCraft";
      version = "0.77.0";
      url = "https://github.com/tangency-labs/solidcraft/releases/download/v0.77.0/solidcraft-0.77.0-linux-x86_64.tar.gz";
      hash = "sha256-7JaA6zqinywE19kOi4gpAbohp3sCYQGr8oA7+dlHfDA=";
      description = "SolidCraft: parametric 3D CAD (community app)";
      homepage = "https://solidcraft.io";
    };
    mailcraft = {
      id = "mailcraft";
      name = "MailCraft";
      version = "0.19.0";
      url = "https://github.com/UCSLabs/mailcraft/releases/download/v0.19.0/mailcraft-0.19.0-linux-x86_64.tar.gz";
      hash = "sha256-j2v6deBRKXV4I2xYYJbf1RnU9fJsWsNYKRkGNRGfzl4=";
      description = "MailCraft: mail, calendar and contacts (community app)";
      homepage = "https://mailcraft.work";
    };
  };
in
lib.mapAttrs (_id: data: mkCraftApp data) catalog
