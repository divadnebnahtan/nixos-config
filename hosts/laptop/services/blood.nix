{ inputs, ... }:
{
  imports = [ inputs.blood-nix.nixosModules.default ];

  programs.blood.enable = true;
}
