{
  description = "My system configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nix-darwin,
      home-manager,
      ...
    }:
    let
      configuration =
        { lib, pkgs, ... }:
        {
          security.pam.services.sudo_local.touchIdAuth = true;

          nix = {
            settings.experimental-features = "nix-command flakes";
            settings.trusted-users = [ "root" "lwijnsma" ];
            distributedBuilds = true;
            buildMachines = [{
              hostName = "dev.lab.lwijnsma.nl";
              sshUser = "lwijnsma";
              sshKey = "/var/root/.ssh/nix-builder";
              system = "x86_64-linux";
              maxJobs = 4;
              supportedFeatures = [ "big-parallel" "kvm" ];
            }];
            optimise.automatic = true;
            gc = {
              automatic = true;
              options = "--delete-older-than 7d";
            };
          };

          nixpkgs.hostPlatform = "aarch64-darwin";
          nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "obsidian" ];

          system.configurationRevision = self.rev or self.dirtyRev or null;

          # Used for backwards compatibility. please read the changelog
          # before changing: `darwin-rebuild changelog`.
          system.stateVersion = 5;

          # User that owns user-scoped options (required for activation as root).
          system.primaryUser = "lwijnsma";

          networking.applicationFirewall.enable = true;

          system.defaults = {
            trackpad.Clicking = true;
            NSGlobalDomain = {
              AppleInterfaceStyleSwitchesAutomatically = true;
              "com.apple.swipescrolldirection" = false;
            };
            dock = {
              magnification = true;
              tilesize = 58;
              largesize = 75;
            };
          };

          # Declare the user that will be running `nix-darwin`.
          users.users.lwijnsma = {
            name = "lwijnsma";
            home = "/Users/lwijnsma";
          };

          # Create /etc/zshrc that loads the nix-darwin environment.
          programs.zsh.enable = true;

          homebrew = {
            enable = true;
            greedyCasks = true;
            onActivation = {
              autoUpdate = true;
              upgrade = true;
              cleanup = "zap";
            };
            masApps = {
              #Creativity
              "Compressor" = 424390742;
              "Final Cut Pro" = 424389933;
              "Logic Pro" = 634148309;
              "MainStage" = 634159523;
              "Motion" = 434290957;
              #Productivity
              "Keynote" = 361285480;
              "Numbers" = 361304891;
              "Pages" = 361309726;
              "Photomator" = 1444636541;
              #Safari Extensions
              "Bitwarden" = 1352778147;
              "Instapaper" = 288545208;
              "Proton Pass for Safari" = 6502835663;
              #Utilities
              "Keka" = 470158793;
              "Tailscale" = 1475387142;
              "Windows App" = 1295203466;
              "WireGuard" = 1451685025;
              "Yubico Authenticator" = 1497506650;
              "WhatsApp" = 310633997;
            };
            brews = [
              "glab"
              "highway"
            ];
            casks = [
              "8bitdo-firmware-updater"
              "8bitdo-ultimate-software"
              "base"
              "audacity"
              "calibre"
              "discord"
              "element"
              "firefox"
              "google-chrome"
              "headlamp"
              "hoppscotch"
              "kindle-comic-converter"
              "lm-studio"
              "logi-options+"
              "minecraft"
              "orchard"
              "pgadmin4"
              "appcleaner"
              "proton-drive"
              "proton-mail"
              "proton-pass"
              "protonvpn"
              "puremac"
              "raspberry-pi-imager"
              "signal"
              "spotify"
              "plex"
              "steam"
              "transmission"
              "iina"
              "zed"
              "zen"
            ];
          };

          environment.systemPackages = with pkgs; [
            uv
            mas
            age
            btop
            cyberduck
            fluxcd
            gnupg
            k9s
            keepassxc
            kubectl
            nil
            nixfmt
            nixd
            nvd
            just
            obsidian
            opentofu
            rustup
            ruff
            sops
            sqlite
            step-cli
            git-credential-manager
          ];
        };

      homeConfiguration =
        {
          config,
          lib,
          pkgs,
          ...
        }:
        {
          home.stateVersion = "26.11";

          programs.zsh = {
            enable = true;
            dotDir = config.home.homeDirectory;
            oh-my-zsh = {
              enable = true;
              plugins = [ "git" ];
            };
            plugins = [
              {
                name = "powerlevel10k";
                src = pkgs.zsh-powerlevel10k;
                file = "share/zsh-powerlevel10k/powerlevel10k.zsh-theme";
              }
            ];
            initContent = lib.mkMerge [
              # p10k instant prompt must stay at the very top of .zshrc.
              (lib.mkBefore ''
                if [[ -r "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh" ]]; then
                  source "''${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-''${(%):-%n}.zsh"
                fi
              '')
              ''
                [[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
              ''
            ];
          };

          programs.zsh.profileExtra = ''
            eval "$(/opt/homebrew/bin/brew shellenv)"

            # OrbStack: command-line tools and integration
            source ~/.orbstack/shell/init.zsh 2>/dev/null || :
          '';

          programs.git = {
            enable = true;
            settings = {
              user = {
                name = "Laurens Wijnsma";
                email = "wijnsmalaurens@gmail.com";
              };
              credential = {
                helper = [
                  ""
                  "/usr/local/share/gcm-core/git-credential-manager"
                ];
                "https://dev.azure.com".useHttpPath = true;
              };
            };
          };

          programs.direnv = {
            enable = true;
            nix-direnv.enable = true;
          };

          programs.vim = {
            enable = true;
            defaultEditor = true;
          };

          programs.wezterm = {
            enable = true;
            enableZshIntegration = true;
            settings = {
              font_size = 14.0;
              line_height = 1.0;
              bold_brightens_ansi_colors = true;
              window_decorations = "RESIZE|INTEGRATED_BUTTONS";
              window_padding = {
                left = "0.5cell";
                right = "0.5cell";
                top = "0.5cell";
                bottom = "0.5cell";
              };
              window_background_opacity = 0.96;
              macos_window_background_blur = 20;
              default_cursor_style = "BlinkingBar";
              font = lib.generators.mkLuaInline ''
                wezterm.font {
                  family = 'JetBrains Mono',
                  weight = 'Medium',
                  harfbuzz_features = { 'calt=0', 'clig=0', 'liga=0' },
                }
              '';
            };
            extraConfig = ''
              local action = wezterm.action

              local scheme = "Catppuccin Frappe"
              if wezterm.gui.get_appearance():find "Dark" then
                scheme = "Catppuccin Mocha"
              end

              return {
                color_scheme = scheme,
                keys = {
                  { key = 'd', mods = 'CMD|SHIFT', action = action.SplitVertical { domain = 'CurrentPaneDomain' } },
                  { key = 'd', mods = 'CMD', action = action.SplitHorizontal { domain = 'CurrentPaneDomain' } },
                  { key = 'k', mods = 'CMD', action = action.ClearScrollback 'ScrollbackAndViewport' },
                  { key = 'w', mods = 'CMD', action = action.CloseCurrentPane { confirm = false } },
                  { key = 'w', mods = 'CMD|SHIFT', action = action.CloseCurrentTab { confirm = false } },
                  { key = 'LeftArrow', mods = 'CMD', action = action.SendKey { key = 'Home' } },
                  { key = 'RightArrow', mods = 'CMD', action = action.SendKey { key = 'End' } },
                  { key = 'p', mods = 'CMD|SHIFT', action = action.ActivateCommandPalette },
                  { key = ',', mods = 'CMD', action = action.SpawnCommandInNewTab { cwd = wezterm.home_dir, args = { 'zed', wezterm.config_file } } },
                },
              }
            '';
          };

          home.sessionPath = [
            "$HOME/.local/bin"
            "$HOME/.lmstudio/bin"
          ];
        };
    in
    {
      darwinConfigurations."MacBook-Pro-van-Laurens" = nix-darwin.lib.darwinSystem {
        modules = [
          configuration
          home-manager.darwinModules.home-manager
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              backupFileExtension = "bak";
              users.lwijnsma = homeConfiguration;
            };
          }
        ];
      };
    };
}
