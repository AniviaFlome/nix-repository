{
  lib,
  stdenv,
  fetchurl,
  fetchFromGitHub,
  autoPatchelfHook,
  makeWrapper,
  cairo,
  ffmpeg_8,
  fontconfig,
  freetype,
  fribidi,
  harfbuzz,
  libGLU,
  libexif,
  libglvnd,
  libpng,
  libxcb,
  libxkbcommon,
  shaderc,
  vulkan-loader,
  wayland,
  zlib,
  mkMultiArchUpdateScript,
  testers,
}:
let
  target = if stdenv.hostPlatform.isDarwin then "macos-arm64" else "linux-x64";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "bloodshot";
  version = "0.1.1";

  src = fetchurl {
    url = "https://github.com/anomalyco/bloodshot/releases/download/v${finalAttrs.version}/bloodshot-${finalAttrs.version}-${target}.tar.gz";
    hash =
      {
        linux-x64 = "sha256-geMYtfzYGxUOEy1KmCgBl5kzyrsnyysX1Tf+UEXeyx8=";
        macos-arm64 = "sha256-512j04C/i0QPE4ANetcUjT0hiCKqUS0DCdQmUMlMlIY=";
      }
      .${target};
  };

  sourceRoot = ".";

  skillSrc = fetchFromGitHub {
    owner = "anomalyco";
    repo = "bloodshot";
    rev = "v${finalAttrs.version}";
    hash = "sha256-kEaZ1t0e1G0Hk7ZvgYYtmVfSoXPeXKmD9dZZEpfnPsg=";
  };

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    cairo
    ffmpeg_8.lib
    fontconfig.lib
    freetype
    fribidi
    harfbuzz
    libGLU
    libexif
    libpng
    libxcb
    libxkbcommon
    stdenv.cc.cc.lib
    wayland
    zlib
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 bloodshot $out/bin/bloodshot

    ${lib.optionalString stdenv.hostPlatform.isLinux ''
      wrapProgram $out/bin/bloodshot \
        --prefix PATH : "${lib.makeBinPath [ shaderc ]}" \
        --prefix LD_LIBRARY_PATH : "${
          lib.makeLibraryPath [
            vulkan-loader
            libglvnd
          ]
        }"
    ''}

    mkdir -p $out/share/skills
    cp -R ${finalAttrs.skillSrc}/skills/bloodshot $out/share/skills/bloodshot

    runHook postInstall
  '';

  passthru = {
    inherit (finalAttrs) skillSrc;
    updateScript = mkMultiArchUpdateScript {
      file = "pkgs/bloodshot/default.nix";
      extraSystems = [
        "aarch64-darwin"
      ];
      extraArgs = [
        "--subpackage=skillSrc"
        "--use-github-releases"
      ];
    };
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
    };
  };

  meta = with lib; {
    description = "A code-first film studio written in Blood";
    homepage = "https://github.com/anomalyco/bloodshot";
    changelog = "https://github.com/anomalyco/bloodshot/releases/tag/v${finalAttrs.version}";
    license = licenses.mit;
    maintainers = [ ];
    mainProgram = "bloodshot";
    platforms = [
      "x86_64-linux"
      "aarch64-darwin"
    ];
    sourceProvenance = [ sourceTypes.binaryNativeCode ];
  };
})
