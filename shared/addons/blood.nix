{ config, lib, pkgs, ... }:

let
  inherit (pkgs) stdenv fetchurl autoPatchelfHook makeWrapper;
  llvm = pkgs.llvmPackages_23;
  clang = llvm.clang.override { inherit (llvm) bintools; };

  blood = stdenv.mkDerivation (finalAttrs: {
    pname = "blood";
    version = "0.0.28";

    # Verify against SHA256SUMS.txt in the upstream release when updating.
    src = fetchurl {
      url = "https://github.com/anomalyco/blood/releases/download/v${finalAttrs.version}/blood-${finalAttrs.version}-linux-x86_64.tar.gz";
      hash = "sha256-ZyL0jsBAcBdZXAU5aCB3EyOFYHcQ8WV+N2aISmSDNls=";
    };

    sourceRoot = ".";
    nativeBuildInputs = [ autoPatchelfHook makeWrapper ];
    buildInputs = [ stdenv.cc.cc.lib ];
    dontStrip = true;
    dontConfigure = true;
    dontBuild = true;

    installPhase = ''
      runHook preInstall
      mkdir -p "$out/lib/blood" "$out/bin"
      cp -a blood blood-dev std-store share *.md *.txt "$out/lib/blood/"
      test -s "$out/lib/blood/std-store/sysroot.k2"
      for name in blood blood-dev; do
        makeWrapper "$out/lib/blood/$name" "$out/bin/$name" \
          --prefix PATH : "${lib.makeBinPath [ clang llvm.bintools llvm.lld llvm.llvm ]}" \
          --set-default BLOOD_LIBLLVM "${lib.getLib llvm.libllvm}/lib/libLLVM.so"
      done
      runHook postInstall
    '';

    meta = {
      homepage = "https://github.com/anomalyco/blood";
      mainProgram = "blood";
      platforms = [ "x86_64-linux" ];
    };
  });
in
{
  options.programs.blood.developmentTools = lib.mkEnableOption "additional Blood development tools and nix-ld libraries";

  config = {
    environment.systemPackages = [ blood ] ++ lib.optionals config.programs.blood.developmentTools (with pkgs; [
      llvmPackages_23.clang
      llvmPackages_23.lld
      llvmPackages_23.llvm
      git
      gcc
      pkg-config
      tree-sitter
    ]);

    programs.nix-ld = lib.mkIf config.programs.blood.developmentTools {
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
  };
}
