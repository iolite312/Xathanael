{
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    inputs.dux-greeter.nixosModules.default
  ];

  boot.loader.systemd-boot.enable = false;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    device = "nodev";
    useOSProber = true;
  };

  boot.kernel.sysctl."net.ipv4.ip_unprivileged_port_start" = 80;

  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "nixos-maniac"; # Define your hostname.

  networking.networkmanager.enable = true;

  time.timeZone = "Europe/Amsterdam";

  hardware.graphics.enable = true;

  programs.hyprland = {
    enable = true;
  };

  programs.dms-greeter = {
    enable = true;
    compositor = {
      name = "hyprland";
      customConfig = ''
        hl.config({
          input = {
              numlock_by_default = true,
          },
        })
      '';
    };

    configHome = "/home/iolite";

    configFiles = [
      "/home/iolite/.config/DankMaterialShell/settings.json"
    ];

    logs = {
      save = true;
      path = "/tmp/dms-greeter.log";
    };
  };

  systemd.user.targets.hyprland-session = {
    description = "Hyprland session";
    bindsTo = [ "graphical-session.target" ];
    wants = [ "graphical-session-pre.target" ];
    after = [ "graphical-session-pre.target" ];
  };

  services.xserver = {
    enable = true;
    xkb = {
      layout = "us";
    };
  };

  users.users.iolite = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "docker"
      "video"
      "render"
    ];
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIDlv/ROyCaJnOxW+tiQ9wntBN3PIXLEExeh/RJzxed3a"
    ];
  };
  users.mutableUsers = true;

  # ! Remove after Rider goes to 2026.3.0 in nixpkgs
  nixpkgs.config.permittedInsecurePackages = [
    "rider-2026.2.4"
  ];

  environment.systemPackages = with pkgs; [
    nano
    wget
    inputs.waterfox.packages.${stdenv.hostPlatform.system}.waterfox-bin
    seahorse
    btop-rocm
    amdgpu_top
    qt6.qtwayland
    adwaita-icon-theme
    cifs-utils
    efibootmgr
    cups-pk-helper
    traceroute
    ffmpeg_8-full
    headsetcontrol
  ];

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
    ];
    config.hyprland.preferred = [
      "hyprland"
      "gtk"
    ];
  };

  programs._1password-gui = {
    enable = true;
    polkitPolicyOwners = [ "iolite" ];
  };
  programs._1password.enable = true;
  programs.zsh.enable = true;
  programs.steam = {
    enable = true;
  };
  programs.obs-studio = {
    enable = true;
    enableVirtualCamera = true;
  };

  virtualisation.docker = {
    enable = true;
    rootless = {
      enable = true;
      setSocketVariable = true;
    };
  };

  programs.dconf = {
    enable = true;
  };

  # Lets unpatched, dynamically linked binaries (LSPs, editor extensions, downloaded tools) run
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      zstd
      openssl
      curl
      icu
      libxml2
      libuuid
      libsecret
      krb5
      expat
      glib
      dbus
      nss
      nspr
      alsa-lib
      cups
      at-spi2-atk
      gtk3
      pango
      cairo
      libdrm
      libgcc
      libgbm
      libxkbcommon
      libx11
      libxcb
      libxcomposite
      libxdamage
      libxext
      libxfixes
      libGL
      libxrandr
      libpulseaudio
      libxcursor
      libxinerama
      libxi
      libxscrnsaver
      libxxf86vm
    ];
  };

  environment.etc = {
    "1password/custom_allowed_browsers" = {
      text = ''
        waterfox
        waterfox-bin
      '';
      mode = "0755";
    };
  };

  services.gnome.gnome-keyring.enable = true;
  security.pam.services.greetd.enableGnomeKeyring = true;
  services.gvfs.enable = true;
  services.udisks2.enable = true;

  environment.sessionVariables = {
    SSH_AUTH_SOCK = "/run/user/1000/gcr/ssh";
    XCURSOR_THEME = "Adwaita";
    XCURSOR_SIZE = "24";
    OLLAMA_HOST = "0.0.0.0";
    OLLAMA_CONTEXT_LENGTH = "64000";
    PATH = "/home/iolite/.local/bin:$PATH";
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      AllowUsers = [ "iolite" ];
      MaxAuthTries = 3;
      PerSourcePenalties = "crash:3600s authfail:3600s max:86400s";
    };
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    google-fonts
  ];

  services.pulseaudio.enable = false;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  services.power-profiles-daemon.enable = true;

  services.accounts-daemon.enable = true;

  services.printing.enable = true;
  services.printing.drivers = [
    pkgs.canon-cups-ufr2
    pkgs.cnijfilter2
  ];
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  networking.firewall.allowedTCPPorts = [
    11434
    3000
    2020
  ];

  fileSystems."/mnt/nas" = {
    device = "//192.168.1.160/nas";
    fsType = "cifs";
    options =
      let
        # this line prevents hanging on network split
        automount_opts = "x-systemd.automount,x-systemd.device-timeout=5s,x-systemd.mount-timeout=5s";

      in
      [
        "${automount_opts},credentials=/home/iolite/smb-secrets"
        "nofail"
        "x-gvfs-show"
        "uid=1000,gid=100"
      ];
  };

  fileSystems."/mnt/Big_D" = {
    device = "/dev/disk/by-uuid/be9ee9ea-b231-47f2-a4c6-a32662cd2f3f";
    fsType = "ext4";
    options = [
      "defaults"
      "x-gvfs-show"
    ];
  };

  fileSystems."/mnt/Small_D" = {
    device = "/dev/disk/by-uuid/ae837c36-87e3-4c6d-b410-abff9e005ed3";
    fsType = "ext4";
    options = [
      "defaults"
      "x-gvfs-show"
    ];
  };

  nixpkgs.config.allowUnfree = true;

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  nix.gc = {
    automatic = true;
    dates = "daily";
    options = "--delete-older-than 7d";
  };

  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocales = [
    "nl_NL.UTF-8/UTF-8"
  ];

  system.stateVersion = "26.05";

}
