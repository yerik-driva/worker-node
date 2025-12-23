{
  description = "driva worker node";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils, ... }:
	flake-utils.lib.eachDefaultSystem (system:
		let
			pkgs = import nixpkgs { inherit system; };
			basePackages = pkgs.symlinkJoin {
				name = "node-stack";
				paths = [
					pkgs.containerd
					pkgs.kubernetes
					pkgs.runc
					pkgs.cni
					pkgs.cni-plugins
					pkgs.cri-tools
					pkgs.wireguard-tools
				];
			};
		in
		{
  			packages.default = pkgs.stdenv.mkDerivation {
  				pname = "worker-node-bundle";
  				version = "1.0";
  				src = self;
  				dontUnpack = true;
  				dontSubstitute = true;

  				buildInputs = [ pkgs.systemd pkgs.gnupg ];
  				nativeBuildInputs = [ pkgs.makeWrapper ];

  				installPhase = ''
    				mkdir -p $out/bin
    				mkdir -p $out/lib/systemd/system
    				mkdir -p $out/etc
            mkdir -p $out/cni-plugins

            ln -s ${pkgs.cni}/etc/* $out/etc/
            ln -s ${pkgs.cni-plugins}/bin/* $out/cni-plugins/
    				ln -s ${basePackages}/bin/* $out/bin/

    				cp -r $src/systemd/* $out/lib/systemd/system
            cp -r $src/etc/* $out/etc/
  				'';
  			};
		});
}
