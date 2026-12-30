{ pkgs, inputs, ... }:
{
  artcraft = pkgs.callPackage ./artcraft.nix { };
  artcraft-extras = import ./artcraft-extras.nix { inherit pkgs; };
  artcraft-launcher = pkgs.callPackage ./artcraft-launcher.nix { };
  gitprompt = pkgs.callPackage ./gitprompt.nix { };
  glb-preview = pkgs.callPackage ./glb-preview.nix { };
  hex-bin = pkgs.callPackage ./hex-bin.nix { hexSrc = inputs.hex; };
  leaf = pkgs.callPackage ./leaf.nix { };
  maia = pkgs.callPackage ./maia.nix { };
  ncro = pkgs.callPackage ./ncro.nix { };
  notebooklm-mcp-cli = pkgs.callPackage ./notebooklm-mcp-cli.nix { };
  nxnative = pkgs.callPackage ./nxnative.nix { };
  nxplay = pkgs.callPackage ./nxplay.nix { };
  sesh = pkgs.callPackage ./sesh.nix { };
  strata = pkgs.callPackage ./strata.nix { };
  swipeaerospace = pkgs.callPackage ./swipeaerospace.nix { };
  usb-android-tethering = pkgs.callPackage ./usb-android-tethering.nix { };
  zuse = pkgs.callPackage ./zuse.nix { };
}
