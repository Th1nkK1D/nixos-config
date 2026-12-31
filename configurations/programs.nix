{
  config,
  inputs,
  pkgs,
  ...
}:
{
  programs = {
    dconf.enable = true;
    dux-search.enable = true;
    dux-shell = {
      enable = true;
      excludePackages = with pkgs; [ matugen ];
      systemd.enable = true;
      plugins = {
        bongoCat.src = "${inputs.dms-plugins-hthienloc}/bongoCat";
        calculator.src = inputs.dms-calculator;
        catWidget.src = inputs.dms-cat-widget;
        claudeCodeUsage.src = inputs.dms-claude-code-usage;
        dankKDEConnect.src = "${inputs.dms-plugins}/DankKDEConnect";
        dmsLenovoBatterySettings.src = inputs.dms-lenovo-battery;
        dockerManager.src = inputs.dms-docker-manager;
        emojiLauncher.src = inputs.dms-emoji-launcher;
        niriDS.src = "${inputs.dms-plugins-hthienloc}/niriDS";
        quickCapture.src = "${inputs.dms-plugins-hthienloc}/quickCapture";
      };
    };
    gnome-disks.enable = true;
    gpu-screen-recorder.enable = true;
    kdeconnect.enable = true;
    nh = {
      enable = true;
      flake = "/home/lkz/Repositories/nixos-config";
    };
    niri = {
      enable = true;
      useNautilus = false;
    };
    nix-ld = {
      enable = true;
      # stdenv.cc.cc.lib + zlib: pip-installed torch/numpy wheels need a 64-bit
      # libstdc++.so.6 and libz.so.1. nvidia package: libcuda.so.1 for the cuda wheels.
      libraries = pkgs.steam-run.args.multiPkgs pkgs ++ [
        pkgs.stdenv.cc.cc.lib
        pkgs.zlib
        config.hardware.nvidia.package
      ];
    };
    obs-studio = {
      enable = true;
      enableVirtualCamera = true;
      plugins = with pkgs.obs-studio-plugins; [ obs-pipewire-audio-capture ];
    };
    steam = {
      enable = true;
      remotePlay.openFirewall = true;
    };
  };
}
