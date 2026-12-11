{
  description = "A very basic flake";

  inputs = {
    nixpkgs-updated-vs.url = "github:NixOS/nixpkgs?ref=pull/571200/merge";
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    vapoursynth-zip-flake.url = "path:./vapoursynth-zip";
    grav1synth-flake.url = "path:./grav1synth";
    descale-flake.url = "path:./vapoursynth-descale";
    wnnm-flake.url = "path:./vapoursynth-wnnm";
    deband-flake.url = "path:./vapoursynth-neo_f3kdb";
    vs-jetpack-flake.url = "path:./vapoursynth-vs-jetpack";
    vs-nlm-flake.url = "path:./vapoursynth-nlm-ispc";
    ffms2.url = "path:./vapoursynth-ffms2";
  };

  outputs = {
    self,
    nixpkgs,
    nixpkgs-updated-vs,
    vapoursynth-zip-flake,
    grav1synth-flake,
    descale-flake,
    wnnm-flake,
    deband-flake,
    vs-jetpack-flake,
    vs-nlm-flake,
    ffms2,
  }: let
    pkgs = nixpkgs.legacyPackages.x86_64-linux;
    pkgs-updated-vs = nixpkgs-updated-vs.legacyPackages.x86_64-linux;
    vs2 = pkgs-updated-vs.python3.withPackages (
      pypkgs:
        with pypkgs; [
          vapoursynth
          vapoursynth-bestsource
          pkgs-updated-vs.vapoursynth-editor
          vapoursynth-zip-flake.packages.x86_64-linux.default
          # pymediainfo
          # numpy
          # tqdm
          # beautifulsoup4
          # vs
          # psutil
        ]
    );

    # vs = pkgs.vapoursynth.withPlugins [
    #   pkgs.vapoursynth-bestsource
    #   pkgs.ffms
    #   # descale-flake.packages.x86_64-linux.default
    #   # wnnm-flake.packages.x86_64-linux.default
    #   # deband-flake.packages.x86_64-linux.default
    #   vs-jetpack-flake.packages.x86_64-linux.default
    #   # vs-nlm-flake.packages.x86_64-linux.default
    # ];
    av1an_u_5 = pkgs.av1an-unwrapped.overrideAttrs rec {
      version = "0.5.2";
      src = pkgs.fetchFromGitHub {
        owner = "rust-av";
        repo = "Av1an";
        rev = "v0.5.2";
        hash = "sha256-JwYnDl9ZSSE+dD+ZAxuN7ywqFN314Ib/9Flh52kL3do=";
      };
      doCheck = false;
      patches = [];
      cargoPatches = [];
      cargoDeps = pkgs.rustPlatform.fetchCargoVendor {
        inherit src;
        hash = "sha256-mxWYXujwp7tYAj9bM/ZhqbyISMjvX+AYG07otcB67pg=";
      };
    };
    svt_essential = pkgs.svt-av1.overrideAttrs {
      version = "4.3.1-fgs_hotfix-Essential";
      src = pkgs.fetchFromGitHub {
        owner = "nekotrix";
        repo = "SVT-AV1-Essential";
        rev = "v${svt_essential.version}";
        hash = "sha256-INiyAFBtPIcrE8uIIlYNkgc51WEUw7RrB2otlBWNhME=";
      };
    };
  in {
    devShells.x86_64-linux.default = pkgs.mkShell {
      buildInputs = [
        pkgs.ffmpeg
        # wnnm-flake.packages.x86_64-linux.default
        # vs
        # (pkgs.av1an.override {
        #   av1an-unwrapped = av1an_u_5;
        #   vapoursynth = vs;
        # })
        vs2
        svt_essential
        # pkgs.mkvtoolnix-cli

        # pkgs.opusTools # Temporal build failure
        # grav1synth-flake.packages.x86_64-linux.default
        # pkgs-updated-vs.vapoursynth-editor
      ];
    };
  };
}
