{ ... }:
{
  imports = [
    ./postgresql.nix
    ./syncthing.nix
    ./tailscale.nix
    ./v4l2loopback.nix
  ];
}
