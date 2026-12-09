{
	description = "Конфигурация для Laptop с DE GNOME";

  inputs = {
		nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    # Стабильная ветка 25.11
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-25.11";

    # Нестабильная ветка пакетов (Unstable)
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    happ-nix = {
      url = "github:d4hl/happ-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Декларативное управление Flatpak приложениями
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=v0.8.0";

    # Смарт очистка билдов системы
    nix-gc-env.url = "github:Julow/nix-gc-env";
	};

	outputs = { nixpkgs, nixpkgs-stable, nixpkgs-unstable, home-manager, nix-flatpak, nix-gc-env, happ-nix, ... }:
    let
      system = "x86_64-linux";
    in {
      nixosConfigurations.maksim = nixpkgs.lib.nixosSystem {
        inherit system;

        # Передаем стабильный срез пакетов во все модули системы
        specialArgs = {
          pkgs-stable = import nixpkgs-stable {
            system = "x86_64-linux";
            config.allowUnfree = true;
          };

          # Нестабильные пакеты
          pkgs-unstable = import nixpkgs-unstable {
            inherit system;
            config.allowUnfree = true;
          };
        };

        modules = [
          ./hosts/root/default.nix

          happ-nix.nixosModules.default

          nix-flatpak.nixosModules.nix-flatpak

          home-manager.nixosModules.home-manager {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;

            home-manager.users.maksim = import ./hosts/maksim/default.nix;
          }

          nix-gc-env.nixosModules.default
        ];
      };
    };
}
