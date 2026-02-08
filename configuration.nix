# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{ config, pkgs, ... }:

let
  # Fetch Home Manager (you can pin a commit later if unstable)
  home-manager = builtins.fetchTarball "https://github.com/nix-community/home-manager/archive/master.tar.gz";
in
{
  nixpkgs.config.allowUnfree = true; # Allow unfree packages like Steam

  imports = [
    ./hardware-configuration.nix
    (import "${home-manager}/nixos")
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  time.timeZone = "Asia/Kolkata";

  i18n.defaultLocale = "en_IN";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_IN";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_IN";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_IN";
  };

  services.xserver.enable = true;
  services.displayManager.gdm.enable = true; # Updated from old name
  services.desktopManager.gnome.enable = true; # Updated from old name

  services.xserver.xkb = {
    layout = "us";
    variant = "dvorak-mac";
    options = "caps:swapescape";
  };

  services.printing.enable = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Enable color management for display calibration
  services.colord.enable = true;

  users.users.sen = {
    isNormalUser = true;
    description = "Sen";
    extraGroups = [ "networkmanager" "wheel" ];
  };

  programs.firefox.enable = true;

  programs.neovim.enable = true;

  environment.variables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };

  environment.shellAliases = {
    vim = "nvim";
    vi = "nvim";
    vimdiff = "nvim -d";
  };

  environment.systemPackages = with pkgs; [
    fastfetch
    neovim
    btop
    git
    brave
    cargo
    rustc
    gcc
    pkg-config
    openssl.dev
    nodejs
    ghostty
    xgamma
    gnomeExtensions.dash-to-dock
    # For display calibration
    gnome-color-manager  # Corrected name (top-level attribute)
    argyllcms
    gnomeExtensions.appindicator  # optional, but often useful
    gnome-shell-extensions  # includes the Extensions app
    gnomeExtensions.transparent-top-bar-adjustable-transparency
  ];

  programs.dconf = {
    enable = true;
    profiles.user.databases = [{
      settings = {
        "org/gnome/desktop/wm/keybindings" = {
          switch-to-workspace-1 = [ "<Super>1" ];
          switch-to-workspace-2 = [ "<Super>2" ];
          switch-to-workspace-3 = [ "<Super>3" ];
        };
        "org/gnome/terminal/legacy/keybindings:/org/gnome/terminal/legacy/keybindings:" = {
          copy = "<Primary>c";
          paste = "<Primary>v";
        };
        "org/gnome/shell" = {
          enabled-extensions = [ "dash-to-dock@micxgx.gmail.com" ];
        };
        "org/gnome/shell/extensions/dash-to-dock" = {
          autohide = false;
          intellihide = false;
          dock-fixed = true;
          dock-position = "BOTTOM";
          extend-height = true;
          transparency-mode = "FIXED";
          background-opacity = 0.8;
          show-apps-at-top = true;
          show-trash = true;
          show-mounts = true;
        };
      };
    }];
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    users.sen = { pkgs, ... }: {
      home.stateVersion = "25.11";
      home.enableNixpkgsReleaseCheck = false; # Suppress version mismatch warning

      xdg.configFile."nvim".source = /home/sen/.dotfiles/nvim;

      home.packages = with pkgs; [
        git
        gcc
        gnumake
        ripgrep
        fd
      ];
    };
  };

  programs.steam.enable = true;

  system.stateVersion = "25.11";
}
