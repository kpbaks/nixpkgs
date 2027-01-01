{
  lib,
  rustPlatform,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "diffbandit";
  version = "0.3.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "CoreyKaylor";
    repo = "diffbandit";
    tag = "v${finalAttrs.version}";
    hash = "sha256-DjyRPLxx24hOdartRlj8/ZiL/QZdp/qU3lisEjqgzwA=";
  };

  cargoHash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";

  passthru.updateScript = nix-update-script { };

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  meta = {
    description = "";
    homepage = "https://github.com/CoreyKaylor/diffbandit";
    changelog = "https://github.com/CoreyKaylor/diffbandit/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kpbaks ];
    mainProgram = "diffbandit";
  };
})
