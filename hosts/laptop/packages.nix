{ pkgs, inputs, unstable, ... }:

{
  # todo: qbittorrent, flameshot, localsend, cava, paprefs,
  #
  # pc: steamtinkerlaunch, bottles, mangohud, gamemode, protonup-qt, protonup-ng (proton-ge), winetricks, gamescope, amdgpu_top
  environment.systemPackages = with pkgs; [
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    feishin
    vlc
    obsidian
    anki
    zed-editor
    ghostty
    # nicotine-plus

    unstable.signal-desktop
    unstable.t3code
    unstable.claude-code

    nodejs_24
    go
    rustc
    cargo
    rustfmt
    clippy
    rust-analyzer
    gcc


    vicinae

    lan-mouse
    v4l-utils
  ];

  programs.nix-ld.enable = true;
  # programs.steam.enable = true;
  programs.obs-studio.enable = true;
  programs.zoom-us.enable = true;
  programs.localsend.enable = true;

}
