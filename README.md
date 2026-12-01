# My Dotfiles

Managed by [Nix Home Manager](https://github.com/nix-community/home-manager).

## Setup

1. Install Nix:

   ```bash
   sh <(curl -L https://nixos.org/nix/install) --daemon
   ```

2. Enable Flakes:

   ```bash
   mkdir -p ~/.config/nix
   echo "experimental-features = nix-command flakes" >> ~/.config/nix/nix.conf
   ```

3. Apply the configuration:
   ```bash
   home-manager switch --flake .#maarten
   ```

## Structure

- `flake.nix`: Flake configuration for Home Manager.
- `home.nix`: Home Manager configuration.
- `dotfiles/`: Dotfiles managed by Home Manager.
- `wayland/`: Wayland-specific configurations.

## Usage

- **Apply changes**: `home-manager switch --flake .#maarten`

## Notes

- The `fonts` directory is symlinked via an activation script.
