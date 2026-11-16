{ inputs, pkgs, ...}: 
{
  home.packages = with pkgs; [
    # swww
    # swaybg
    inputs.hypr-contrib.packages.${pkgs.stdenv.hostPlatform.system}.grimblast
    hyprpicker
    grim
    slurp
    swappy
    wl-clip-persist
    wf-recorder
    wayland
    hyprsunset
    # nixpkgs' build (not the hyprland flake's, which is broken - see nixos-native/display.nix)
    hyprland-guiutils
  ];

  systemd.user.targets.hyprland-session.Unit.Wants = [ "xdg-desktop-autostart.target" ];
  wayland.windowManager.hyprland = {
    # Hyprland itself comes from programs.hyprland (nixos-native/display.nix).
    package = null;
    portalPackage = null;
    enable = true;
    configType = "lua";
    xwayland = {
      enable = true;
      # hidpi = true;
    };
    # enableNvidiaPatches = false;
    systemd.enable = true;
    
  };
}
