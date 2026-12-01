{ config, pkgs, ... }:

{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "maarten";
  home.homeDirectory = "/home/maarten";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "24.05"; # Please read the comment before changing.

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = [
    # # Adds the 'hello' command to your environment. It prints a friendly
    # # "Hello, world!" when run.
    # pkgs.hello

    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
    pkgs.age
    pkgs.fastfetch
    pkgs.sops
    pkgs.zsh-autocomplete
  ];

  home.sessionPath = [
    "$HOME/.platformio/penv/bin"
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # Shell config
    ".zshrc".source = ./dotfiles/.zshrc;

    # Config directory files
    ".config/alacritty/alacritty.toml".source = ./dotfiles/.config/alacritty/alacritty.toml;
    ".config/alacritty/oxocarbon.toml".source = ./dotfiles/.config/alacritty/oxocarbon.toml;
    ".config/fastfetch/config.jsonc".source = ./dotfiles/.config/fastfetch/config.jsonc;

    # Neovim (managed as individual files)
    ".config/nvim/init.lua".source = ./dotfiles/.config/nvim/init.lua;
    ".config/nvim/.neoconf.json".source = ./dotfiles/.config/nvim/.neoconf.json;
    ".config/nvim/lazy-lock.json".source = ./dotfiles/.config/nvim/lazy-lock.json;
    ".config/nvim/lazyvim.json".source = ./dotfiles/.config/nvim/lazyvim.json;
    ".config/nvim/stylua.toml".source = ./dotfiles/.config/nvim/stylua.toml;

    # Nix config
    ".config/nix/nix.conf".source = ./dotfiles/.config/nix/nix.conf;

    # Wayland-specific files
    ".config/environment.d/gdk.conf".source = ./wayland/.config/environment.d/gdk.conf;
  };

  # Activation script to handle directories that can't be managed by home.file
  home.activation.setupDotfiles = ''
    # Create parent directories if they don't exist
    mkdir -p ~/.config
    mkdir -p ~/.local/share

    # Remove existing symlinks/directories to avoid conflicts
    rm -rf ~/.local/share/fonts

    # Create symlinks for directories using absolute paths
    ln -s /home/maarten/dev/Personal/dotfiles/dotfiles/.local/share/fonts ~/.local/share/fonts
  '';

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/maarten/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    # EDITOR = "emacs";
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
  
  programs.zsh = {
    enable = true;
    enableCompletion = false;
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;
    antidote = {
      enable = true;
      plugins = [
        "marlonrichert/zsh-autocomplete"
      ];
    };

    initContent = ''
      fastfetch
    '';
  };
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.alacritty.enable = true;
  programs.neovim.enable = false;
  
  services.gpg-agent = {
    enable = true;
    defaultCacheTtl = 1800;
    enableSshSupport = true;
  };

  sops = {
    defaultSopsFile = ./secrets.yaml;
    age.keyFile = "/home/maarten/.config/sops/age/keys.txt";

    secrets."hermes-env" = {
      format = "yaml";
    };
  };

  # https://hermes-agent.nousresearch.com/docs/getting-started/nix-setup#add-the-flake-input-1
  services.hermes-agent = {
    enable = true;
    gateway.enable = true;

    settings.model = {
      provider = "custom";
      default = "mistral-small-latest";
      base_url = "https://api.mistral.ai/v1";
      key_env = "MISTRAL_API_KEY";
    };
    
    environmentFiles = [ 
      config.sops.secrets."hermes-env".path 
    ];
  };
}
