{pkgs, ...}: {
  home.packages = with pkgs; [libqalculate];

  programs.dank-material-shell.plugins = let
    mkPlugin = extraSettings: {
      enable = true;
      settings = {enabled = true;} // extraSettings;
    };
  in {
    calculator = mkPlugin {
      calcEngine = "qalc";
      alwaysActive = true;
      noTrigger = true;
    };
    dankKDEConnect = mkPlugin {
      selectedDeviceId = "c7bc322559214d9885b2509e457eb5c6";
    };
    systemMonitorPlus = mkPlugin {
      cpuUsageEnabled = true;
      ramUsageEnabled = true;
      diskPartitionUsageEnabled = true;
      cpuTempEnabled = false;
      gpuTempEnabled = false;
      cpuUsageVisualStyle = "gauge";
      ramUsageVisualStyle = "gauge";
      diskPartitionUsageVisualStyle = "gauge";
    };
  };
}
