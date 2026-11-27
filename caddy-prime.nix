{
  buildGo126Module,
  writableTmpDirAsHomeHook,
  git,
}:
let
  buildGoModule = buildGo126Module;
in
buildGoModule (finalAttrs: {
  pname = "caddy-prime";
  version = "2.11.9";

  src = ./.;

  nativeBuildInputs = [
    writableTmpDirAsHomeHook
    git
  ];

  vendorHash = "sha256-uy4gXcsRpijRtpSwqMCJGsXNOpnmi5Qad+bZS4vUwPE=";

  # See https://discourse.nixos.org/t/rethink-goproxy/23534/11
  overrideModAttrs = (
    oldAttrs: {
      impureEnvVars = oldAttrs.impureEnvVars or [ ] ++ [
        "NIX_GITHUB_PRIVATE_USERNAME"
        "NIX_GITHUB_PRIVATE_PASSWORD"
      ];
      preBuild = ''
        cat > $HOME/.netrc <<EOF
        machine github.com
            login $NIX_GITHUB_PRIVATE_USERNAME
            password $NIX_GITHUB_PRIVATE_PASSWORD
        EOF
        chmod 600 $HOME/.netrc
      '';
    }
  );

  ldflags = [
    "-s"
    "-w"
    "-X github.com/caddyserver/caddy/v2.CustomVersion=${finalAttrs.version}-prime"
  ];

  env = {
    GOPRIVATE = "github.com/socheatsok78/*";
  };

  tags = [
    "nobadger"
    "nomysql"
    "nopgx"
  ];
})
