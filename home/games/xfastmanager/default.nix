{
  pkgs ? import <nixpkgs> {},
}:
pkgs.rustPlatform.buildRustPackage rec {
  pname = "xfastmanager";
  version = "1.3.2";

  src = pkgs.fetchFromGitHub {
    owner = "CCA3370";
    repo = "XFast-Manager";
    rev = "v${version}";
    hash = "sha256-AH3UbOQlV8+wqidzIVi2k/pSVYBUXayU3o+QBQbVqPQ=";
  };

  cargoHash = "sha256-PIoc5oNeYmXCiQFX8NrScDuT1HmIKpuFhT3gtTKrHIg=";

  npmDeps = pkgs.fetchNpmDeps {
    inherit src;
    hash = "sha256-A7h+FpZFbUyYkuGiSP4nP+7RXPEHRvoZkMmm+tADnuE=";
  };

  nativeBuildInputs = with pkgs; [
    pkg-config
    perl
    nodejs
    npmHooks.npmConfigHook
    cargo-tauri.hook
    wrapGAppsHook3
  ];

  buildInputs = with pkgs; [
    sqlite
    openssl
    webkitgtk_4_1
  ];

  patches = [./xfastmanager.patch];

  TAURI_SIGNING_PRIVATE_KEY = "";
}
