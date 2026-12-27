{
  description = "Darwin system flake";

  inputs = {
    base-nixpkgs.url = "github:ck3mp3r/flakes?dir=base-nixpkgs";
    nixpkgs-release.url = "github:nixos/nixpkgs/release-26.11";

    nixpkgs-unstable.follows = "base-nixpkgs/unstable";
    nixpkgs.follows = "base-nixpkgs/stable";

    nix-darwin = {
      url = "github:lnl7/nix-darwin";
      inputs.nixpkgs.follows = "base-nixpkgs/stable";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nu-mods = {
      url = "github:ck3mp3r/nu-mods";
      inputs.nixpkgs.follows = "base-nixpkgs/unstable";
    };

    laio = {
      url = "github:ck3mp3r/laio-cli";
      inputs.nixpkgs.follows = "base-nixpkgs/unstable";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "base-nixpkgs/unstable";
    };

    topiary-nu = {
      url = "github:ck3mp3r/flakes?dir=topiary-nu";
      inputs.nixpkgs.follows = "base-nixpkgs/unstable";
    };

    nu-mcp = {
      url = "github:ck3mp3r/nu-mcp";
      inputs.nixpkgs.follows = "base-nixpkgs/unstable";
    };

    nu-agent = {
      url = "github:ck3mp3r/nu-agent";
      inputs.nixpkgs.follows = "base-nixpkgs/unstable";
    };

    apple-container = {
      url = "https://github.com/apple/container/releases/download/1.0.0/container-1.0.0-installer-signed.pkg";
      flake = false;
    };

    herdr-bin = {
      url = "https://github.com/herdrdev/herdr/releases/download/v0.9.5/herdr-macos-aarch64";
      flake = false;
    };

  };

  outputs = {
    apple-container,
    base-nixpkgs,
    herdr-bin,
    home-manager,
    laio,
    nix-darwin,
    nixpkgs-unstable,
    nu-agent,
    nu-mcp,
    nu-mods,
    self,
    sops-nix,
    topiary-nu,
    ...
  }: let
    hosts = import ./hosts.nix;
    # bin/hm exports this from `scutil --get LocalHostName`; empty under pure eval,
    # so an unlisted or manually-evaluated host resolves to no roles.
    host = hosts.${builtins.getEnv "DARWIN_HOST"} or {};

    system =
      builtins.currentSystem
      or (import <nixpkgs> {}).stdenv.hostPlatform.system;
    inherit (nix-darwin.lib) darwinSystem;
    inherit (home-manager.lib) homeManagerConfiguration;
    stateVersion = "26.11";

    overlays = [
      base-nixpkgs.overlays.default
      (final: prev: {
        # Custom packages from flake inputs
        ai = nu-mods.packages.${system}.ai;
        apple-container-src = apple-container;
        # c5t = c5t.packages.${system}.context;
        laio = laio.packages.${system}.default;
        nu-mcp-tools = nu-mcp.packages.${system}.mcp-tools;
        nu-mcp = nu-mcp.packages.${system}.default;
        nu-agent-src = nu-agent;
        topiary = topiary-nu.packages.${system}.default;

        # Override Python packages to use Python 3.13
        mitmproxy = final.python313Packages.toPythonApplication final.python313Packages.mitmproxy;
        speedtest-cli = final.python314Packages.toPythonApplication final.python313Packages.speedtest-cli;

        # The nixpkgs herdr builds libghostty-vt with zig 0.16, whose generated
        # stage1 C no longer compiles with clang 23 on Darwin. Use the upstream
        # macOS arm64 binary instead.
        herdr =
          if final.stdenv.hostPlatform.isDarwin && final.stdenv.hostPlatform.isAarch64
          then
            final.stdenv.mkDerivation {
              pname = "herdr";
              version = "0.9.5";
              dontUnpack = true;
              nativeBuildInputs = [final.makeBinaryWrapper final.installShellFiles];
              installPhase = ''
                install -Dm555 ${herdr-bin} $out/bin/herdr
                installShellCompletion --cmd herdr \
                  --bash <("$out/bin/herdr" completion bash) \
                  --fish <("$out/bin/herdr" completion fish) \
                  --zsh <("$out/bin/herdr" completion zsh)
                wrapProgram $out/bin/herdr --suffix PATH : ${final.lib.makeBinPath [final.python3Minimal]}
              '';
              meta.mainProgram = "herdr";
            }
          else prev.herdr;
      })
    ];

    pkgs = import nixpkgs-unstable {
      inherit system overlays;
      config = {allowUnfree = true;};
    };

    makeDarwinConfiguration = args: let
      defaults = {
        casks = [];
        roles = host.roles or [];
      };
      config = defaults // args;
    in
      darwinSystem {
        inherit pkgs;
        modules = [
          home-manager.darwinModules.home-manager
          (import ./modules/darwin.nix {
            inherit system pkgs stateVersion sops-nix;
            inherit (config) username casks roles;
            hostConfig = host;
            revision = self.rev or self.dirtyRev or null;
          })
        ];
      };

    makeHomemanagerConfiguration = args: let
      defaults = {
        casks = [];
        roles = host.roles or [];
      };
      config = defaults // args;
    in
      homeManagerConfiguration {
        inherit pkgs;
        modules = [
          (import ./modules/home.nix {
            inherit pkgs stateVersion system sops-nix;
            inherit (config) username roles;
            hostConfig = host;
            homeDirectory =
              if pkgs.stdenv.hostPlatform.isLinux
              then "/home/${config.username}"
              else "/Users/${config.username}";
          })
        ];
      };
  in {
    darwinConfigurations = {
      "christian" = makeDarwinConfiguration {
        username = "christian";
        casks = [
        ];
      };
    };

    formatter.${system} = pkgs.alejandra;

    homeConfigurations = {
      christian = makeHomemanagerConfiguration {username = "christian";};
    };
  };
}
