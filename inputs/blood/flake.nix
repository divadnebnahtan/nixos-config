
{
  description = "Blood compiler and complete development toolchain";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    blood-x86_64 = {
      url = "tarball+https://github.com/anomalyco/blood/releases/download/v0.0.19/blood-0.0.19-linux-x86_64.tar.gz";
      flake = false;
    };

    blood-aarch64 = {
      url = "tarball+https://github.com/anomalyco/blood/releases/download/v0.0.19/blood-0.0.19-linux-arm64.tar.gz";
      flake = false;
    };
  };

  outputs = inputs@{ self, nixpkgs, ... }:
    let
      lib = nixpkgs.lib;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      forAllSystems = lib.genAttrs systems;

      version = "0.0.19";

      mkBlood = pkgs:
        let
          system = pkgs.stdenv.hostPlatform.system;

          src = {
            x86_64-linux = inputs.blood-x86_64;
            aarch64-linux = inputs.blood-aarch64;
          }.${system} or (
            throw "Blood: unsupported platform ${system}"
          );

          llvm = pkgs.llvmPackages_21;
        in
        pkgs.stdenv.mkDerivation {
          pname = "blood";
          inherit version src;

          nativeBuildInputs = with pkgs; [
            autoPatchelfHook
            makeWrapper
          ];

          buildInputs = with pkgs; [
            stdenv.cc.cc.lib
            glibc
            zlib
            zstd
            openssl
            libffi
            libxml2
            ncurses
            llvm.libcxx
          ];

          dontUnpack = true;
          dontConfigure = true;
          dontBuild = true;
          dontStrip = true;

          installPhase = ''
            runHook preInstall

            mkdir -p "$out/lib/blood" "$out/bin"

            cp -a "$src"/. "$out/lib/blood/"
            chmod -R u+w "$out/lib/blood"

            test -f "$out/lib/blood/blood"
            test -s "$out/lib/blood/std-store/sysroot.k2"

            chmod +x "$out/lib/blood/blood"

            makeWrapper "$out/lib/blood/blood" \
              "$out/bin/blood" \
              --prefix PATH : "${lib.makeBinPath [
                llvm.clang
                llvm.lld
                pkgs.binutils
                pkgs.pkg-config
              ]}"

            if [ -f "$out/lib/blood/blood-dev" ]; then
              chmod +x "$out/lib/blood/blood-dev"

              makeWrapper "$out/lib/blood/blood-dev" \
                "$out/bin/blood-dev" \
                --prefix PATH : "${lib.makeBinPath [
                  llvm.clang
                  llvm.lld
                  pkgs.binutils
                ]}"
            fi

            runHook postInstall
          '';

          meta = {
            description = "Blood programming language compiler";
            homepage = "https://github.com/anomalyco/blood";
            mainProgram = "blood";
            platforms = systems;
          };
        };

      developmentPackages = pkgs:
        let
          llvm = pkgs.llvmPackages_21;
        in
        with pkgs; [
          # Blood compiler and standard library
          (mkBlood pkgs)

          # Native compiler toolchain
          llvm.clang
          llvm.clang-tools
          llvm.llvm
          llvm.lld
          llvm.lldb
          llvm.libclang
          llvm.compiler-rt
          gcc
          binutils
          glibc.dev
          glibc.static

          # Build systems
          gnumake
          cmake
          ninja
          pkg-config
          autoconf
          automake
          libtool
          just

          # Debugging
          gdb
          valgrind
          strace
          ltrace
          patchelf
          elfutils
          file
          bloaty

          # Profiling and benchmarking
          hyperfine
          linuxPackages.perf
          heaptrack
          time

          # WebAssembly
          binaryen
          wabt
          wasmtime

          # Testing and scripting
          (python3.withPackages (ps: with ps; [
            pytest
            hypothesis
            requests
            numpy
          ]))

          nodejs
          bun

          # Comparative compiler benchmarks
          rustc
          cargo
          go

          # Git and repository management
          git
          git-lfs
          gh
          delta

          # Development utilities
          ripgrep
          fd
          jq
          jaq
          tree
          fzf
          bat
          watchexec
          coreutils
          findutils
          diffutils
          gnugrep
          gnused
          gawk
          which

          # Networking and archives
          curl
          wget
          cacert
          openssl
          gnutar
          gzip
          unzip
          zip
          xz
          zstd

          # Formatting
          nixfmt-rfc-style
          shellcheck
          shfmt

          # Graphics diagnostics
          vulkan-tools
          mesa-demos
        ];

      developmentLibraries = pkgs: with pkgs; [
        stdenv.cc.cc.lib
        zlib
        zstd
        openssl
        libffi
        libxml2
        ncurses
        pcre2

        # Graphics and windowing
        wayland
        wayland-protocols
        libxkbcommon
        libGL
        libglvnd
        mesa
        vulkan-loader
        vulkan-headers

        # X11
        xorg.libX11
        xorg.libXcursor
        xorg.libXi
        xorg.libXrandr
        xorg.libXext

        # Fonts and text
        fontconfig
        freetype
        harfbuzz

        # Audio
        alsa-lib
        libpulseaudio

        # LLVM
        llvmPackages_21.libclang
        llvmPackages_21.libcxx
      ];

    in {
      # nix build
      packages = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
          blood = mkBlood pkgs;
        in {
          inherit blood;
          default = blood;
        }
      );

      # nix run
      apps = forAllSystems (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.blood}/bin/blood";
        };
      });

      # Expose pkgs.blood
      overlays.default = final: prev: {
        blood = mkBlood final;
      };

      # Importable NixOS module
      nixosModules.default =
        { config, pkgs, lib, ... }:

        let
          cfg = config.programs.blood;
        in {
          options.programs.blood = {
            enable = lib.mkEnableOption
              "Blood programming language";

            development = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = ''
                Install the complete Blood development,
                debugging and benchmarking toolchain.
              '';
            };
          };

          config = lib.mkIf cfg.enable {
            nixpkgs.overlays = [
              self.overlays.default
            ];

            environment.systemPackages =
              if cfg.development then
                developmentPackages pkgs
                ++ developmentLibraries pkgs
              else
                [ pkgs.blood ];

            nix.settings.experimental-features = [
              "nix-command"
              "flakes"
            ];

            programs.direnv = lib.mkIf cfg.development {
              enable = true;
              nix-direnv.enable = true;
            };
          };
        };

      # nix develop
      devShells = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
          llvm = pkgs.llvmPackages_21;
        in {
          default = (pkgs.mkShell.override {
            stdenv = llvm.stdenv;
          }) {
            name = "blood-development";

            nativeBuildInputs =
              developmentPackages pkgs;

            buildInputs =
              developmentLibraries pkgs;

            CC = "${llvm.clang}/bin/clang";
            CXX = "${llvm.clang}/bin/clang++";

            LLVM_CONFIG =
              "${llvm.llvm.dev}/bin/llvm-config";

            LIBCLANG_PATH =
              "${llvm.libclang.lib}/lib";

            shellHook = ''
              echo "Blood development environment"
              echo "-----------------------------"
              blood --version
              clang --version | head -n1
              echo "LLVM $(llvm-config --version)"
            '';
          };
        }
      );

      formatter = forAllSystems (system:
        nixpkgs.legacyPackages.${system}.nixfmt-rfc-style
      );
    };
}
