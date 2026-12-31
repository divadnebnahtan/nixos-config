{ pkgs, inputs, ... }:

{
  nixpkgs.overlays = [
    inputs.blood.overlays.default
  ];

  environment.systemPackages = with pkgs; [
    blood
    blood.toolchain
    git
    gcc
    pkg-config
    tree-sitter
  ];

  programs.nix-ld = {
    enable = true;

    libraries = with pkgs; [
      ncurses
      zlib
      zstd
      stdenv.cc.cc.lib
      libxml2
      libffi
      openssl
    ];
  };
}
