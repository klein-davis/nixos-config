{ config, inputs, pkgs, myOptions, ... }:
{
  services = {
    xserver = {
      enable = true;

      xkb.layout = "us";
      xkb.variant = "";

      videoDrivers = if (myOptions.enable-nvidia-gpu == true) then [ "nvidia" ] else []
      ++ (if (myOptions.enable-amd-gpu == true) then [ "amdgpu" ] else []);
      deviceSection = ''Option "TearFree" "True"'';
    };

    libinput = {
      enable = true;
      mouse.accelProfile = "flat";
      touchpad.accelProfile = "flat";
    };
  };
  
  services.desktopManager.plasma6.enable = true;

  # Enable the Hyperland Desktop Environment
  services.displayManager = {
    defaultSession = "hyprland";
    sddm = {
      enable = true;
      wayland.enable = true;
    };
  };

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    # Single Hyprland for SDDM's session, start-hyprland and the user profile;
    # home-manager sets package = null so it can't shadow this one in PATH.
    # Upstream's nix/default.nix supplies `glaze-hyprland` (nixpkgs' glaze,
    # version-compatible) as a buildInput, but find_package(glaze) in
    # CMakeLists.txt isn't locating it, so CMake falls back to FetchContent
    # git-cloning glaze live - which Nix's sandboxed build blocks (no
    # network). Force FetchContent to use the already-fetched nixpkgs glaze
    # source instead, sidestepping the live clone entirely.
    package = (inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland).overrideAttrs (old: {
      # A reconnected output (e.g. the desktop's middle DP-2, which drops HPD
      # ~16s after DPMS off) comes back lit as a brand-new monitor. Remember
      # DPMS-off outputs across a short disconnect so it returns dark.
      patches = (old.patches or []) ++ [
        ../patches/hyprland-keep-dpms-off-on-reconnect.patch
      ];
      cmakeFlags = (old.cmakeFlags or []) ++ [
        "-DFETCHCONTENT_SOURCE_DIR_GLAZE=${pkgs.glaze.src}"
      ];
      # Upstream's postInstall wraps Hyprland with hyprland-guiutils (welcome/
      # dialog/run/update-screen helpers) on PATH. hyprland-guiutils fails to
      # build right now - it's compiled with gcc 15 but links against
      # hyprtoolkit's libhyprtoolkit.so, which was built with gcc 16 and
      # exports std::format symbols the gcc 15 libstdc++ doesn't have
      # (upstream ABI mismatch between the two sibling flakes, not something
      # fixable from this config). Drop hyprland-guiutils from the PATH wrap
      # so Hyprland itself still builds; this only loses those optional
      # helper utilities, not core compositor functionality.
      postInstall = ''
        wrapProgram $out/bin/Hyprland \
          --suffix PATH : ${pkgs.lib.makeBinPath [ pkgs.binutils pkgs.pciutils pkgs.pkgconf ]}
      '';
    });
    # Keep XDPH from the same flake as Hyprland (wiki: don't mix versions), and
    # point it at our patched build - the flake's own Hyprland pulls in the
    # broken hyprland-guiutils/hyprtoolkit via its PATH wrap.
    portalPackage = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland.override {
      hyprland = config.programs.hyprland.package;
    };
  };

  xdg.portal = {
    enable = true;
    config.common.default = "*";
  };
}
