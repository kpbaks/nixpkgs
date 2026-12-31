{
  lib,
  stdenv,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  openssl,
  makeWrapper,
  makeFontsConf,
  dejavu_fonts,
  noto-fonts,
  noto-fonts-color-emoji,
  stix-two,
  versionCheckHook,
  nix-update-script,
}:
let
  # Match upstream flake.nix: src/render/text/cosmic.rs lists fallbacks for
  # text (DejaVu and Noto), math (STIX), and emoji (Noto Color Emoji).
  # The render tests also need fonts (CONTRIBUTING.md).
  fontsConf = makeFontsConf {
    fontDirectories = [
      dejavu_fonts
      noto-fonts
      noto-fonts-color-emoji
      stix-two
    ];
  };
in

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "mddog";
  version = "2.2.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "qu8n";
    repo = "mddog";
    tag = "v${finalAttrs.version}";
    hash = "sha256-hnXOpmgynnUYdChIhiBj+JnvAsFQpapuJGJQemgyE8I=";
  };

  cargoHash = "sha256-BlO/W3mp7vNbKEbB7dq/ePfn5vS40UQxMMtowEYw6X0=";

  postPatch = ''
    substituteInPlace tests/help.rs --replace-fail /bin/bash ${stdenv.shell}
  '';

  checkType = "debug";
  checkFlags = [
    # Waits for a view after a trace event that can occur after the view.
    "--skip=forward_reopens_the_file_back_left_at_the_same_text"
    # Font-dependent bidi layout places two characters out of order.
    "--skip=override_characters_reverse_letters"
  ];

  preCheck = lib.optionalString stdenv.hostPlatform.isLinux ''
    export FONTCONFIG_FILE=${fontsConf}
  '';

  nativeBuildInputs = [
    pkg-config
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [ makeWrapper ];

  buildInputs = [
    openssl
  ];

  postInstall = lib.optionalString stdenv.hostPlatform.isLinux ''
    wrapProgram $out/bin/mdd --set-default FONTCONFIG_FILE ${fontsConf}
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Read Markdown in your terminal like it's on GitHub or Obsidian, with big headings, diagrams, and math";
    homepage = "https://mddog.dev";
    downloadPage = "https://github.com/qu8n/mddog";
    changelog = "https://github.com/qu8n/mddog/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.mit;
    maintainers = with lib.maintainers; [ kpbaks ];
    mainProgram = "mddog";
  };
})
