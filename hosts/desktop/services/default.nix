{ ... }:
{
  imports = [
    ./blood.nix
    ./postgresql.nix
    ./syncthing.nix
    ./tailscale.nix
    ./v4l2loopback.nix
  ];
}
