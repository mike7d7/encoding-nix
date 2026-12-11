{
  description = "VapourSynth Zig Image Process ⚡🎞️";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
  };

  outputs = {nixpkgs, ...}: let
    pkgs = import nixpkgs {
      system = "x86_64-linux";
    };
    python = pkgs.python3;

    source-code = pkgs.fetchFromGitHub {
      owner = "dnjulek";
      repo = "vapoursynth-zip";
      rev = "f6a4c86ee086ad51897796da6e92e6c154e0539c";
      hash = "sha256-2fBx+bshMjQBFCAO2GZbLh7W4ARin5LY69WOa1RmhkU=";
    };

    vszip = python.pkgs.buildPythonPackage {
      pname = "vapoursynth-zip";
      version = "git";
      format = "other";

      src = source-code;

      nativeBuildInputs = [pkgs.zig.hook];

      zigDeps = pkgs.zig.fetchDeps {
        pname = "vapoursynth-zip";
        version = "git";
        src = source-code;
        fetchAll = true;
        hash = "sha256-tWAiUVbYTWbocyZdzsyE0ya1mrO40AKzq13P0VjinFM=";
      };

      # Copied from ly's template
      postConfigure = ''
        ln -s $zigDeps "$ZIG_GLOBAL_CACHE_DIR/p"
      '';

      buildPhase = ''
        runHook preBuild
        zig build -Doptimize=ReleaseSafe -Dcpu=baseline
        runHook postBuild
      '';

      # Install into vapoursynth/plugins for autoloading
      installPhase = ''
        runHook preInstall
        plugindir=$out/${python.sitePackages}/vapoursynth/plugins
        mkdir -p "$plugindir"
        cp zig-out/lib/libvszip.so "$plugindir/"
        runHook postInstall
      '';

      propagatedBuildInputs = [python.pkgs.vapoursynth];
    };
  in {
    packages.x86_64-linux.default = vszip;
  };
}
