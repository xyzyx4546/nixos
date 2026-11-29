{pkgs, ...}: let
  fontPkgs = with pkgs; [
    nunito
    nerd-fonts.jetbrains-mono
  ];
in {
  fonts.fontconfig.enable = true;
  home.packages = fontPkgs;

  home.file.".local/share/fonts".source = pkgs.runCommand "hm-fonts" {} ''
    mkdir -p $out
    find -L ${toString fontPkgs} -name "*.ttf" -exec cp {} $out/ \;
  '';
}
