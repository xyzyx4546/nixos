{pkgs ? import <nixpkgs> {}, ...}:
pkgs.appimageTools.wrapType2 rec {
  pname = "simlink";
  version = "2.0.0";

  src = pkgs.fetchurl {
    name = "${pname}-${version}.AppImage";
    url = "https://dl.navigraph-cdn.com/software/simlink/linux/Navigraph%20Simlink-x86_64.AppImage";
    hash = "sha256-p5XSzoyUomOuFjmNq2BbGSOTdrle4zlmpbD4BhQQqmw=";
  };
}
