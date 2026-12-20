{
  lib,
  rustPlatform,
  fetchFromTangled,
  stdenv,
  pkg-config,
  aws-lc,
  zstd,
  rust-jemalloc-sys,
  gitMinimal,
  git-lfs,
  git-lfs-transfer,
  openssh,
  sqlite,
  cacert,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "tangled-knot";
  version = "1.20.2";

  __structuredAttrs = true;

  src = fetchFromTangled {
    did = "did:plc:j5hmlfdrwkvtxm7cjmu7j2is";
    tag = "v${finalAttrs.version}";
    hash = "sha256-k5qfFx6arXOLVx1lVnzSVZtUfaUL87HK6mlVwbRJ2/Y=";
  };

  cargoHash = "sha256-5aLpTKwO720S/9WROkh/mLcqHLpve8eSUsMTm/h5fHM=";

  postPatch = ''
    # remove linker overrides
    rm .cargo/config.toml
  '';

  cargoBuildFlags = [
    "--package=knot-server"
  ];

  cargoTestFlags = [
    "--package=knot-*"
  ];

  cargoCheckType = "debug";

  # Upstream's tests seem to specifically be targetting Linux (with access to /proc/self/ in multiple places),
  # so trying to keep track of which tests happen to work on Darwin isn't feasible.
  doCheck = !stdenv.hostPlatform.isDarwin;

  nativeBuildInputs = [
    pkg-config
  ];

  buildInputs = [
    aws-lc
    zstd
    rust-jemalloc-sys
  ];

  nativeCheckInputs = [
    gitMinimal
    git-lfs
    openssh # ssh-keygen
  ];

  checkInputs = [
    sqlite
  ];

  preCheck = ''
    export SSL_CERT_FILE=${cacert}/etc/ssl/certs/ca-bundle.crt
    export KNOT_LFS_CONFORMANCE=skip
  '';

  meta = {
    description = "Git server for the federated ATProto forge Tangled";
    homepage = "https://tangled.org/tangled.org/core/tree/master/knot2";
    changelog = "https://tangled.org/tangled.org/core/tags/v${finalAttrs.version}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [
      niklaskorz
    ];
    mainProgram = "knot-server";
  };
})
