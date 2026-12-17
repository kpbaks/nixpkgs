# TODO: finish adapting https://github.com/ShayanAbbas1/dbdelve/blob/main/nix/package.nix
# to nixpkgs
{
  lib,
  rustPlatform,
  fetchFromGitHub,
  cmake,
  pkg-config,
  fontconfig,
  freetype,
  libxkbcommon,
  sqlite,
  vulkan-loader,
  zstd,
  stdenv,
  libx11,
  libxcb,
  wayland,
  duckdb,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "dbdelve";
  version = "0.8.2";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "ShayanAbbas1";
    repo = "dbdelve";
    tag = "v${finalAttrs.version}";
    hash = "sha256-8zonzVene/Bi8Y4Wcw4zFb7ieXEvzmuJ5hioXVZUyp8=";
  };

  cargoHash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";

  nativeBuildInputs = [
    cmake
    pkg-config
    rustPlatform.bindgenHook
  ];

  buildInputs = [
    fontconfig
    freetype
    libxkbcommon
    sqlite
    vulkan-loader
    zstd
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    libx11
    libxcb
    wayland
  ];

  # Build the app and the bundled ODBC bridge plugin
  cargoBuildFlags = [
    "-p"
    "dbdelve"
    "-p"
    "dbdelve-plugin-odbc"
  ];

  env = {
    DUCKDB_INCLUDE_DIR = "${lib.getDev duckdb}/include";
    DUCKDB_LIB_DIR = "${lib.getLib duckdb}/lib";
  };

  # TODO: do version check hook if applicable

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fast and lightweight DB Client made in Rust and GPUI";
    homepage = "https://dbdelve.github.io/";
    downloadPage = "https://github.com/ShayanAbbas1/dbdelve";
    changelog = "https://github.com/ShayanAbbas1/dbdelve/releases/tag/${finalAttrs.src.tag}";
    license = with lib.licenses; [
      lgpl21Only
      ofl
      gpl3Only
      mit
    ];
    maintainers = with lib.maintainers; [ kpbaks ];
    platforms = lib.platforms.linux ++ lib.platforms.darwin;
    mainProgram = "dbdelve";
  };
})
