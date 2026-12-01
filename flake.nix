{
  description = "Home Manager configuration of maarten";

  inputs = {
    # Specify the source of Home Manager and Nixpkgs.
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix.url = "github:Mic92/sops-nix";
    # https://hermes-agent.nousresearch.com/docs/getting-started/nix-setup#add-the-flake-input-1
    hermes-agent.url = "github:NousResearch/hermes-agent";

  };

  outputs =
    { nixpkgs, home-manager, hermes-agent, sops-nix, ... }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      homeConfigurations."maarten" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;

        # Specify your home configuration modules here, for example,
        # the path to your home.nix.
        modules = [ 
          sops-nix.homeManagerModules.sops
          hermes-agent.homeManagerModules.default
          ./home.nix 
        ];

        # Optionally use extraSpecialArgs
        # to pass through arguments to home.nix
      };
    };
}
