{ inputs, lib, myOptions, pkgs, pkgsBundle, ... }: {

  imports = []
    ++ [(import ./blender.nix)]                     # 3D modeling/animation suite
    ++ [(import ./deskflow.nix)]                    # Share mouse/keyboard across computers
    ++ [(import ./docker.nix)]                      # Container runtime
    ++ [(import ./flatpak.nix)]                     # Flatpak sandboxed app support
    ++ [(import ./lmstudio.nix)]                    # LM Studio programs
    ++ [(import ./rustdesk-client.nix)]             # RustDesk client + unattended-access service
    ++ [(import ./openrgb.nix)]                     # OpenRGB for lighting control
    ++ [(import ./steam.nix)]                       # Steam integration
    ++ [(import ./voicestudio.nix)]                 # ElevenLabs alternative
    ++ [(import ./wireshark.nix)]                   # Network protocol analyzer
    ;

  nixpkgs.config.allowUnfree = true;

  services.udev.packages = with pkgs; [ arduino ];

  environment.systemPackages = with pkgs; [
    # Desktop apps
    arduino-cli                           # Arduino command-line tool
    arduino-ide                           # Arduino IDE
    bitwarden-desktop                     # Bitwarden desktop app
    pkgsBundle.pkgs-old.chromium          # Chromium Web Browser
    collabora-desktop                     # Collabora Office desktop app
    easyeffects                           # Audio effects for PipeWire
    en-croissant                          # Chess GUI/toolkit
    pkgsBundle.pkgs-stable.freecad        # 3D CAD modeler (unstable fails to build ifcopenshell/boost)
    fretboard                             # Guitar chord lookup
    ghidra                                # Software reverse engineering suite
    pkgsBundle.pkgs-stable.gimp           # Image editor
    gnome-sound-recorder                  # Simple sound recorder
    google-chrome                         # Proprietary Web Browser
    gparted                               # Partition manager
    kicad                                 # Electronics design (EDA) suite
    libreoffice                           # Office productivity suite
    linux-wifi-hotspot                    # GUI hotspot creator
    # nixpkgs build drops libz from the binary RPATH; drop override once upstream fixes it
    (localsend.overrideAttrs (o: {        # Cross-platform AirDrop alternative
      postFixup = (o.postFixup or "") + ''
        patchelf --add-rpath ${lib.makeLibraryPath [ zlib ]} $out/app/localsend/localsend_app
      '';
    }))
    mission-center                        # CPU/Mem/Disk/Network/GPU monitor
    mission-planner                       # ArduPilot ground station
    # FIXME: fails to build with Qt 6.12; re-enable once nixpkgs#576411 reaches nixos-unstable
    # musescore                             # Music notation software
    nemo                                  # file manager
    nextcloud-client                      # Nextcloud file sync client
    nwg-look                              # GTK Config editor
    obsidian                              # Notetaking software
    onlyoffice-desktopeditors             # OnlyOffice office suite
    # orca-slicer                           # 3D Printer Slicer
    openscad
    packet
    pavucontrol                           # pulseaudio volume controle (GUI)
    pkgsBundle.pkgs-unstable.poliedros    # Multi-type dice roller
    prismlauncher                         # minecraft launcher
    pkgsBundle.pkgs-stable.qalculate-gtk  # calculator
    qdirstat                              # Graphical disk usage analyzer
    qpwgraph                              # Audio Routing Software
    remmina                               # RDP Client
    rpi-imager                            # Raspberry Pi imaging utility
    viewnior                              # Image Viewer
    wdisplays                             # Wayland display configuration GUI
    webcamoid                             # Webcam effects/capture app
    winboat                               # Run Windows apps on Linux

    # CLI utils
    inputs.alejandra.defaultPackage.${myOptions.system}  # Nix code formatter
    alsa-utils                            # ALSA sound utilities
    aria2                                 # Multi-connection/torrent downloader
    bitwise                               # cli tool for bit / hex manipulation
    bleachbit                             # cache cleaner
    bluetuith                             # TUI for bluetooth connections
    bluez                                 # Bluetooth audio tools
    bluez-tools                           # Bluetooth audio tools
    busybox                               # unused tools, remove if not needed for a while
    caligula                              # TUI iso flasher
    claude-code
    cliphist                              # clipboard manager
    cloc                                  # Count lines of code
    cmatrix                               # Matrix-style falling characters
    inputs.nur-pkgs.packages.${pkgs.stdenv.hostPlatform.system}.computer-use-linux
    ddcutil                               # Screen brightness
    devenv                                # Reproducible dev environments
    dig                                   # DNS lookup tool
    distrobox                             # Containerized Linux distros via podman/docker
    dust                                  # Intuitive disk usage (du replacement)
    entr                                  # perform action when file change
    entropy                               # Scan codebase for secrets/high-entropy lines
    eza                                   # ls replacement
    fastfetch                             # Fetch program
    fd                                    # find replacement
    ffmpeg                                # Audio/video conversion and streaming
    file                                  # show file information
    firefox-devtools-mcp                  # mcp for firefox control
    foot                                  # Terminal Emulator
    fzf                                   # Fuzzy finder
    gettext                               # Translation Tools
    gh                                    # GitHub CLI
    git                                   # Version Controll
    git-lfs                               # Git extension for large files
    glib                                  # Core GLib C library
    graphviz                              # Graph layout/rendering (dot), used by plantuml
    gtrash                                # rm replacement, put deleted files in system trash
    gtt                                   # google translate TUI
    hexdump                               # Hex viewer (util-linux)
    imv                                   # Image Viewer
    iperf3                                # Client to Client bandwidth tester
    jdk                                   # Java Development Kit (OpenJDK)
    jq jqp                                # JSON Tools
    killall                               # Kill processes by name (psmisc)
    lavat                                 # Lava lamp simulation in the terminal
    libcaca                               # Text-mode graphics library
    libnotify                             # Send desktop notifications
    lux                                   # Video Downloader
    mediainfo                             # Video file info
    mpv                                   # vide player
    ncdu                                  # disk space
    nethogs
    nh                                    # Usefull Nix Tools
    nitch                                 # systhem fetch util
    nix-prefetch-github                   # Prefetch sources from GitHub
    nixos-generators                      # Build NixOS images (ISO, qcow2, etc.)
    nixpkgs-review                        # Used to review nixpkgs pr's
    nmap                                  # Network Scanning Tool
    ntfs3g                                # NTFS drivers?
    nvd                                   # Nix/NixOS package version diff tool
    opencode                              # AI coding agent for the terminal
    openssl                               # TLS/SSL cryptography library
    osc                                   # Remote clipboard
    p7zip                                 # Command line 7-Zip archiver
    pamixer                               # Pulseaudio CLI mixer
    plantuml                              # Text-to-UML diagram generator
    playerctl                             # controller for media players
    poweralertd                           # UPower-based battery alerts
    pr-tracker                            # Nixpkgs PR channel tracker
    qlcplus                               # Open Source DMX Controller
    qrencode                              # QR code generator
    ripgrep                               # grep replacement
    scope-tui                             # Terminal Oscilloscope
    ser2net                               # Serial connections over IP
    speedtest-cli                         # Internet Speedtesting tool
    stress                                # Benchmark workload generator
    tailcat                               # Netcat over Tailscale's data plane
    timidity                           # Terminal MIDI player
    tmux                                  # Terminal Multiplexer
    todo                                  # cli todo list
    tree                                  # Show file tree
    ttyper                                # Terminal typing test
    udiskie                               # Removable disk automounter
    unrar                                 # Utility for RAR archives
    unzip                                 # Extract .zip archives
    usbip-ssh                             # USB Port over SSH
    valgrind                              # c memory analyzer
    w3m                                   # Text-mode web browser
    waypaper                              # GUI wallpaper setter for Wayland
    waypipe                               # Network proxy for Wayland apps
    wayvnc                                # VNC server for wlroots compositors
    wev                                   # Wayland event viewer
    wgcf                                  # Unofficial Cloudflare Warp CLI
    wget                                  # Download files over HTTP/HTTPS/FTP
    wiremix                               # Simple TUI mixer for PipeWire
    wl-clipboard                          # clipoard utils for wayland (wl-copy, wl-paste)
    xdg-utils                             # Desktop integration CLI tools
    inputs.nur-pkgs.packages.${pkgs.stdenv.hostPlatform.system}.xtool
    xxd                                   # Hex dump tool
    yazi                                  # terminal file manager
    yt-dlp                                # Video/audio downloader
    zenity                                # Display dialogs from shell scripts
    zip                                   # Create/modify zip archives
    zram-generator                        # Systemd zram swap generator
    zsh-fzf-tab                           # Fuzzy tab completion for zsh

    # Background stuff
    clang-tools                           # C/C++ tooling (clangd, clang-format, ...)
    python315                             # Python interpreter
    nodejs

    # Games
    ## Utils
    protonplus                            # Wine/Proton compatibility tools manager
    # winetricks

    ## Cli games
    _2048-in-terminal                     # 2048 game in the terminal
    nethack                               # Roguelike dungeon crawler
    vitetris                              # Terminal Tetris clone

    ## Emulation
    # cemu
    dolphin-emu                           # GameCube/Wii emulator
    dosbox-x                              # DOS emulator
    pkgsBundle.pkgs-unstable.eden         # Switch emulator
    sameboy                               # Game Boy/Game Boy Color emulator
    snes9x                                # SNES emulator
  ];

  fonts.packages = with pkgs; [
    font-awesome                          # Icon font
    nerd-fonts.jetbrains-mono             # JetBrains Mono Nerd Font
    # jetbrains-mono
    pkgsBundle.pkgs-old.nerdfonts         # Legacy full Nerd Fonts bundle
    # (pkgsBundle.pkgs-old.nerdfonts.override { fonts = [ "JetBrainsMono" ]; })
    # (nerdfonts.override { fonts = [ "NerdFontsSymbolsOnly" ]; })
    noto-fonts                            # Broad-coverage Noto font family
    powerline-fonts                       # Powerline-patched fonts
    powerline-symbols                     # Powerline glyph/symbol font
  ];
}
