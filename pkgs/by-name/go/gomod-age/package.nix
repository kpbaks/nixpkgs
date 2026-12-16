{
  lib,
  buildGoModule,
  fetchFromGitHub,
  nix-update-script,
}:

buildGoModule (finalAttrs: {
  pname = "gomod-age";
  version = "0.1.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "fchimpan";
    repo = "gomod-age";
    tag = "v${finalAttrs.version}";
    hash = "sha256-tsa/4PljiHrujjJDalupoF4b+TrtxhadQJAX9XDzLQo=";
  };

  vendorHash = "sha256-g+yaVIx4jxpAQ/+WrGKxhVeliYx7nLQe/zsGpxV4Fn4=";

  ldflags = [ "-s" ];

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "A CI gate that checks whether Go module dependencies have been published long enough";
    homepage = "https://github.com/fchimpan/gomod-age";
    changelog = "https://github.com/fchimpan/gomod-age/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.unfree; # FIXME: nix-init did not find a license
    maintainers = with lib.maintainers; [ kpbaks ];
    mainProgram = "gomod-age";
  };
})
