{
  description = "Vaultwarden as an independent HaNix application";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
      package = pkgs.vaultwarden;
      iconPackage = pkgs.runCommand "hanix-vaultwarden-icon" { } ''
        install -Dm444 ${./assets/hanix-app.svg} "$out/share/hanix/icon.svg"
      '';
      lightIconPackage = pkgs.runCommand "hanix-vaultwarden-light-icon" { } ''
        install -Dm444 ${./assets/hanix-app-light.svg} "$out/share/hanix/icon.svg"
      '';
    in {
      packages.${system} = { default = package; hanixIcon = iconPackage; hanixIconLight = lightIconPackage; };
      nixosModules.default = ./vaultwarden.nix;
      hanixApps.vaultwarden = {
        schemaVersion = 1;
        appId = "hanix.vaultwarden";
        instanceId = "vaultwarden";
        title = "Vaultwarden";
        description = "Personal password vault and Bitwarden-compatible client service.";
        icon = "/assets/apps/vaultwarden.svg";
        lightIcon = "/assets/apps/light/vaultwarden.svg";
        iconAsset = iconPackage;
        lightIconAsset = lightIconPackage;
        sourceRevision = if self ? rev then self.rev else if self ? dirtyRev then self.dirtyRev else "uncommitted";
        version = package.version;
        systems = [ system ];
        capabilities = { web = true; sso = false; storage = true; vip = true; };
        module = self.nixosModules.default;
        inherit package;
        units = [ "vaultwarden.service" ];
        mainUnit = "vaultwarden.service";
        port = 8222;
        readiness = "http";
        readinessPath = "/alive";
        startupTimeout = 90;
        shutdownTimeout = 45;
        resources = { cpuShares = 50; memoryBytes = 268435456; };
        dependencies = [ ];
        storage = [ "/srv/hanix/apps/vaultwarden" ];
      };
      checks.${system}.application = pkgs.runCommand "hanix-vaultwarden-contract" { } ''
        test -e ${package}/bin/vaultwarden
        test '${package.version}' = 1.37.5
        test -f ${./vaultwarden.nix}
        test -s ${iconPackage}/share/hanix/icon.svg
        test -s ${lightIconPackage}/share/hanix/icon.svg
        touch "$out"
      '';
    };
}
