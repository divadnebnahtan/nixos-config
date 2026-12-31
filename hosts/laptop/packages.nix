{ pkgs, inputs, unstable, ... }:

{
  imports = [ ../../shared/addons/blood.nix ];

  # todo: qbittorrent, flameshot, localsend, cava, paprefs,
  #
  # pc: steamtinkerlaunch, bottles, mangohud, gamemode, protonup-qt, protonup-ng (proton-ge), winetricks, gamescope, amdgpu_top
  environment.systemPackages = with pkgs; [
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    feishin
    glib.bin # Electron uses gio to move files to the system trash.
    vlc
    obsidian
    anki
    zed-editor
    ghostty
    # nicotine-plus
    vicinae
    qbittorrent

    unstable.signal-desktop
    unstable.t3code
    unstable.claude-code
    unstable.codex

    nodejs_24
    go
    rustc
    cargo
    rustfmt
    clippy
    rust-analyzer
    gcc


    lan-mouse
    v4l-utils

    unstable.postgresql_19
  ];

  programs.nix-ld.enable = true;
  # programs.steam.enable = true;
  programs.obs-studio.enable = true;
  programs.zoom-us.enable = true;
  programs.localsend.enable = true;

}
