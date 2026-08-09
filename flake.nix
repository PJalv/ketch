{
  description = "Fast, stateless CLI for web search and scrape — with a Synthetic (synthetic.new) backend.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      packages = forAllSystems (system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          default = pkgs.buildGoModule {
            pname = "ketch";
            version = "0.14.0-synthetic";

            src = self;

            # Vendor directory is committed for hermetic builds.
            vendorHash = null;
            proxyVendor = false;

            subPackages = [ "." ];

            ldflags = [
              "-s"
              "-w"
            ];

            # Several backends need network at test time; the offline-safe unit
            # tests pass during development. Skip the check phase to keep the
            # Nix build hermetic.
            doCheck = false;

            meta = {
              description = "Fast, stateless CLI for web search and scrape (with Synthetic backend)";
              homepage = "https://github.com/1broseidon/ketch";
              license = nixpkgs.lib.licenses.mit;
              mainProgram = "ketch";
              platforms = systems;
            };
          };
        });
    };
}
