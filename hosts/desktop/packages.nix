{ pkgs, inputs, unstable, ... }:

let
  forceXWayland = package: executable:
    pkgs.symlinkJoin {
      name = "${package.name}-xwayland";
      paths = [ package ];
      nativeBuildInputs = [ pkgs.makeWrapper ];

      postBuild = ''
        wrapProgram $out/bin/${executable} \
          --unset NIXOS_OZONE_WL \
          --add-flags "--ozone-platform=x11"
      '';
    };
in
{
  imports = [
    ../../shared/addons/blood.nix
  ];

  # todo: qbittorrent, flameshot, cava, paprefs,
  # pc: steamtinkerlaunch, bottles, mangohud, gamemode, protonup-qt, protonup-ng (proton-ge), winetricks, gamescope, amdgpu_top
  environment.systemPackages = with pkgs; [
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    feishin
    vlc
    (forceXWayland obsidian "obsidian")
    anki
    zed-editor
    ghostty
    nicotine-plus
    prismlauncher
    qbittorrent
    (forceXWayland unstable.signal-desktop "signal-desktop")

    (forceXWayland unstable.t3code "t3code-desktop")
    unstable.claude-code
    unstable.codex

    go
    nodejs_24
    rustc
    cargo
    rustfmt
    clippy
    rust-analyzer
    gcc

    glib.bin # used by electron
  ];

  programs.nix-ld.enable = true;
  programs.steam.enable = true;
  programs.obs-studio.enable = true;
  programs.zoom-us.enable = true;
  programs.localsend.enable = true;

  programs.blood.developmentTools = true;
}
