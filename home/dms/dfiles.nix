{inputs, ...}: {
  imports = [inputs.dfiles.homeModules.default];

  programs.dux-files = {
    enable = true;
    systemd.enable = true;
    portal = {
      enable = true;
      preferred = true;
      desktop = "hyprland";
    };
    settings = {
      density = "compact";
      defaultView = "list";
      vimKeys = true;
      showSystemPartitions = true;
      recentFiles = false;
      windowTitleBars = false;
      newTabFolder = "home";
      newWindowFolder = "home";
      startupFolder = "home";
    };
  };
}
