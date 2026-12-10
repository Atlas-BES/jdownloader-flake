{
  lib,
  stdenv,
  fetchurl,
  jre,
  unzip,
  coreutils,
  bash,
  sources,
  headless ? false,
}:

let
  # 512x512 icon from the official Flathub manifest (pinned commit). The
  # launcher jar itself only carries small in-app images.
  icon = fetchurl {
    url = "https://raw.githubusercontent.com/flathub/org.jdownloader.JDownloader/56c1b95c8aadff81483cfe8cd2ae4879b2d5994b/org.jdownloader.JDownloader.png";
    hash = "sha256-tUU7QcNfVsycX6EsCzSk+AxA8MDf04NVrTERDcGkSVI=";
  };

  runtimePath = lib.makeBinPath [
    jre
    unzip
    coreutils
    bash
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "jdownloader2";
  inherit (sources) version;

  src = fetchurl {
    inherit (sources) url hash;
  };

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm644 $src $out/share/jdownloader/JDownloader.jar
    install -Dm644 ${icon} $out/share/icons/hicolor/512x512/apps/jdownloader2.png
    install -Dm644 ${./jdownloader2.desktop} $out/share/applications/jdownloader2.desktop
    install -Dm755 ${./jdownloader2-wrapper.sh} $out/bin/jdownloader2

    substituteInPlace $out/bin/jdownloader2 \
      --replace-fail '@jre@' '${jre}' \
      --replace-fail '@unzip@' '${unzip}' \
      --replace-fail '@sourceJar@' "$out/share/jdownloader/JDownloader.jar" \
      --replace-fail '@runtimePath@' '${runtimePath}' \
      --replace-fail '@headless@' '${if headless then "-Djava.awt.headless=true" else ""}'

    runHook postInstall
  '';

  passthru = {
    inherit headless;
  };

  meta = {
    description = "Download manager for many one-click hosters, with GUI and headless modes";
    homepage = "https://jdownloader.org/jdownloader2";
    downloadPage = "https://jdownloader.org/download/index";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryBytecode ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "jdownloader2";
  };
})