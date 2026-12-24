{
  lib,
  fetchurl,
  appimageTools,
  nix-update-script,
}:

let
  pname = "anx-reader";
  version = "1.15.0-beta.10";

  src = fetchurl {
    url = "https://github.com/Anxcye/anx-reader/releases/download/v${version}/Anx-Reader-linux-${version}-x86_64.AppImage";
    hash = "sha256-dqQVYN3GyjXtwrWMWI5o+FaETRHRKOhcVg3doI2BVa4=";
  };

  appimageContents = appimageTools.extract {
    inherit pname version src;
  };
in
appimageTools.wrapType2 {
  inherit pname version src;

  extraPkgs =
    pkgs: with pkgs; [
      alsa-lib
      cups
      gst_all_1.gst-plugins-base
      gst_all_1.gst-plugins-good
      gst_all_1.gstreamer
      libepoxy
      libgbm
      libxkbcommon
      mesa
      nspr
      nss
    ];

  extraInstallCommands = ''
    install -m 444 -D ${appimageContents}/com.anxcye.anx_reader.desktop $out/share/applications/anx-reader.desktop
    substituteInPlace $out/share/applications/anx-reader.desktop \
      --replace-warn 'Exec=AppRun' 'Exec=anx-reader'
    install -m 444 -D ${appimageContents}/anx-reader.png $out/share/icons/hicolor/256x256/apps/anx-reader.png
  '';

  # Linux builds currently only ship in v1.15.0-beta.* prereleases.
  passthru.updateScript = nix-update-script {
    extraArgs = [ "--version=unstable" ];
  };

  meta = with lib; {
    description = "Featuring powerful AI capabilities and supporting various e-book formats, it makes reading smarter and more focused";
    homepage = "https://anx.anxcye.com";
    changelog = "https://github.com/Anxcye/anx-reader/releases/tag/v${version}";
    license = licenses.mit;
    maintainers = [ ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "anx-reader";
    sourceProvenance = [ sourceTypes.binaryNativeCode ];
  };
}
