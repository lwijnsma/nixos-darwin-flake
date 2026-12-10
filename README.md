# nixos-darwin-flake

My macOS setup, managed with [nix-darwin](https://github.com/nix-darwin/nix-darwin) and [home-manager](https://github.com/nix-community/home-manager) as a single flake.

- `flake.nix`: system packages, Homebrew (brews, casks, Mac App Store apps), zsh, git, direnv, vim and WezTerm.
- `upgrade.sh`: updates `flake.lock`, builds, shows the diff with `nvd`, then switches after confirmation.

## Usage

Apply the configuration:

```sh
sudo darwin-rebuild switch --flake .#MacBook-Pro-van-Laurens
```

Upgrade everything, or only specific inputs:

```sh
./upgrade.sh
./upgrade.sh nixpkgs
```
