{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    serene-zola = { url = "github:isunjn/serene"; flake = false; };
  };
  
  outputs = { self, nixpkgs, serene-zola}:
    let
      themeName = "serene";
      pkgs = import nixpkgs { system = "x86_64-linux"; };
    in
    {
      packages.x86_64-linux.default = with pkgs; stdenv.mkDerivation {
        name = "robbins-page-zola";
        src = ./.;
        buildInputs = with pkgs; [ zola ];
        nativeBuildInputs = with pkgs; [ cacert ];
        configurePhase = ''
          runHook preConfigure
          mkdir -p "themes/${themeName}"
          cp -r ${serene-zola}/* "themes/${themeName}"
          runHook postConfigure
        '';
        buildPhase = ''
          runHook preBuild
          export SSL_CERT_FILE=${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt
          zola build
          runHook postBuild
        '';
        installPhase = ''
          runHook preInstall
          cp -r public $out
          runHook postInstall
        '';
      };
      devShells."x86_64-linux".default = pkgs.mkShell {
          packages = [ pkgs.zola ];
          shellHook = ''
            mkdir -p themes
            ln -snf "${serene-zola}" "themes/${themeName}"
          '';
        };
    };
}
