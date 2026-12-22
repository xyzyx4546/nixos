{
  pkgs ? import <nixpkgs> {},
  ...
}: let
  python = pkgs.python314;
in
  python.pkgs.buildPythonApplication rec {
    pname = "autoortho";
    version = "3.5.0";
    pyproject = true;

    src = pkgs.fetchFromGitHub {
      owner = "ProgrammingDinosaur";
      repo = "autoortho4xplane";
      tag = version;
      hash = "sha256-O3ZP55wcoGwEEEZkwsW2V6StlOhO567dsZH/tk68pB8=";
    };

    build-system = [
      python.pkgs.poetry-core
    ];

    buildInputs = with pkgs; [
      libjpeg
    ];

    dependencies = with python.pkgs; [
      flask
      flask-socketio
      geocoder
      packaging
      psutil
      mfusepy
      requests
      pyside6
      numpy
      locust
      zstandard
      httpx
      curl-cffi
    ];

    pythonRelaxDeps = ["curl-cffi"];

    patches = [./autoortho.patch];

    preBuild = ''
      make -C autoortho/aopipeline -f Makefile.linux release-bundle
    '';

    postInstall = ''
      makeWrapper ${pkgs.lib.getExe python} $out/bin/autoortho \
        --add-flags "-m autoortho" \
        --prefix PYTHONPATH : "$out/${python.sitePackages}:$PYTHONPATH"
    '';
  }
