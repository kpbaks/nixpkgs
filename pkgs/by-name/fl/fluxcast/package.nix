{
  lib,
  python3Packages,
  fetchFromGitHub,
  ffmpeg,
  fontconfig,
  glib,
  gobject-introspection,
  gst_all_1,
  gtk3,
  iproute2,
  iw,
  libayatana-appindicator,
  libnotify,
  nix-update-script,
  pipewire,
  pulseaudio,
  versionCheckHook,
  wf-recorder,
  wpa_supplicant,
  wrapGAppsHook3,
  xrandr,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "fluxcast";
  version = "0.3.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "IlyaP358";
    repo = "fluxcast";
    tag = "v${finalAttrs.version}";
    hash = "sha256-ZFcXmZQNpLi4G5qjkv3FzPsdwf3mh5yUnojNg5Gh8Gw=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail 'version = "0.1.5"' 'version = "${finalAttrs.version}"'
    substituteInPlace src/version.py \
      --replace-fail '__installed_version__ = "dev"' '__installed_version__ = "${finalAttrs.version}"'
  '';

  build-system = [
    python3Packages.hatchling
  ];

  nativeBuildInputs = [
    gobject-introspection
    wrapGAppsHook3
  ];

  buildInputs = [
    gtk3
    libayatana-appindicator
    pipewire
  ]
  ++ (with gst_all_1; [
    gstreamer
    gst-libav
    gst-plugins-bad
    gst-plugins-base
    gst-plugins-good
    gst-plugins-ugly
  ]);

  dependencies = with python3Packages; [
    dbus-next
    pillow
    pychromecast
    pygobject3
    pystray
    tkinter
    upnpclient
  ];

  nativeCheckInputs = [
    glib
    python3Packages.unittestCheckHook
  ];

  preCheck = ''
    export PYSTRAY_BACKEND=dummy
  '';

  unittestFlags = [ "--start-directory=tests" ];

  pythonImportsCheck = [
    "main"
  ];

  postInstall = ''
    substituteInPlace "$out/${python3Packages.python.sitePackages}/ui/tray.py" \
      --replace-fail '[_PY, _MAIN,' '["'"$out"'/bin/fluxcast",'
    rm "$out/bin/fluxcast-install-system"
    install -Dm644 meta/fluxcast.desktop -t "$out/share/applications"
    install -Dm644 src/assets/flcast_logo_512x512.png "$out/share/icons/hicolor/512x512/apps/fluxcast.png"
  '';

  dontWrapGApps = true;

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [
      ffmpeg
      glib
      gst_all_1.gstreamer
      iproute2
      iw
      libnotify
      pulseaudio
      wf-recorder
      wpa_supplicant
      xrandr
    ])
  ];

  preFixup = ''
    makeWrapperArgs+=("''${gappsWrapperArgs[@]}")
  '';

  doInstallCheck = true;
  nativeInstallCheckInputs = [ versionCheckHook ];

  postInstallCheck = ''
    export HOME="$TMPDIR"
    export FONTCONFIG_FILE="${fontconfig.out}/etc/fonts/fonts.conf"

    for element in pipewiresrc videoconvert videoscale videorate x264enc h264parse hlssink2 mpegtsmux rtpmp2tpay avenc_aac pulsesrc; do
      ${lib.getExe' gst_all_1.gstreamer "gst-inspect-1.0"} "$element" > /dev/null
    done

    PYTHONPATH="$out/${python3Packages.python.sitePackages}:$PYTHONPATH" \
      PYSTRAY_BACKEND=dummy ${python3Packages.python.interpreter} -P - <<PY
    import subprocess
    from types import SimpleNamespace
    from unittest.mock import patch
    from ui import tray

    assert tray.__file__.startswith("$out/")
    with patch.object(tray, "_launch") as launch, patch.object(tray, "_monitor_name", return_value=None), patch.object(tray, "_profile_args", return_value=[]):
        tray._start_wfd(SimpleNamespace(address="test", name="test"), None)
        tray._start_dlna(SimpleNamespace(friendly_name="test"), None)
        tray._start_cast(SimpleNamespace(cast_info=SimpleNamespace(friendly_name="test")), None)
    for call in launch.call_args_list:
        command = call.args[0]
        assert command[0] == "$out/bin/fluxcast"
        assert subprocess.check_output([command[0], "--version"], text=True).strip() == "FluxCast ${finalAttrs.version}"
    PY
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Stream your Linux desktop to a Smart TV via Miracast/WFD, DLNA, or Chromecast";
    homepage = "https://fluxcast.dev/";
    downloadPage = "https://github.com/IlyaP358/fluxcast";
    changelog = "https://github.com/IlyaP358/fluxcast/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
    maintainers = with lib.maintainers; [ kpbaks ];
    mainProgram = "fluxcast";
  };
})
