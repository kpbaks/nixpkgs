{
  lib,
  buildGoModule,
  fetchFromGitHub,
  versionCheckHook,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "pumba";
  version = "1.6.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "alexei-led";
    repo = "pumba";
    tag = finalAttrs.version;
    hash = "sha256-coB6XlPmOUb4RFrC6fzHSw1EEG+mQg2QUdVYZeRYCRI=";
  };

  vendorHash = "sha256-nkSUzVhBXmITZcl6QLX4HTF+o4RdkCMC0vsA8OuGn+Y=";

  ldflags = [
    "-s"
    "-X main.version=${finalAttrs.version}"
    "-X main.commit=${finalAttrs.src.tag}"
    "-X main.branch=main"
    "-X main.buildTime=DATE=1970-01-01T00:00:00+00:00" # Output of `date --iso-8601=seconds --utc --date='@0'`
  ];

  postInstall = ''
    mv $out/bin/cmd $out/bin/pumba
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Chaos testing, network emulation, and stress testing tool for containers";
    homepage = "https://github.com/alexei-led/pumba";
    changelog = "https://github.com/alexei-led/pumba/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ kpbaks ];
    mainProgram = "pumba";
  };
})
