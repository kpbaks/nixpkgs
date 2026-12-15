{
  lib,
  rustPlatform,
  fetchFromGitHub,
  curl,
  pkg-config,
  cmake,
  aws-lc,
  libxkbcommon,
  oniguruma,
  openssl,
  rdkafka,
  zlib,
  zstd,
  stdenv,
  wayland,
  nix-update-script,
  versionCheckHook,
  tzdata,
  cacert,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "yozefu";
  version = "0.0.32";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "MAIF";
    repo = "yozefu";
    tag = "v${finalAttrs.version}";
    hash = "sha256-F1mU5aPp2YM4aMaK6zpK6YZdaV10ivENfR3CAv7KnVc=";
  };

  cargoHash = "sha256-oLoEPgCYPvtRjS3tRT8IZfim5B3uonCwuh+3ZlNTbZc=";

  env.RUSTFLAGS = "--cfg tokio_unstable";

  nativeBuildInputs = [
    curl
    pkg-config
    cmake
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    aws-lc
    curl
    libxkbcommon
    oniguruma
    openssl
    rdkafka
    zlib
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    wayland
  ];

  __darwinAllowLocalNetworking = true;

  postPatch = ''
    substituteInPlace \
      crates/command/src/headless/formatter/plain_formatter_test.rs \
      crates/lib/tests/mod.rs \
      crates/tui/src/component/mod_test.rs \
      --replace-fail '"Europe/Paris"' '"${tzdata}/share/zoneinfo/Europe/Paris"'
  '';

  preCheck = ''
    export SSL_CERT_FILE=${cacert}/etc/ssl/certs/ca-bundle.crt
  '';

  checkFlags = [
    "--skip=command::create_filter::test_success"
  ];

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "TUI application for exploring data of a kafka cluster";
    homepage = "https://maif.github.io/yozefu/";
    downloadPage = "https://github.com/MAIF/yozefu";
    changelog = "https://github.com/MAIF/yozefu/blob/${finalAttrs.src.rev}/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kpbaks ];
    mainProgram = "yozf";
  };
})
