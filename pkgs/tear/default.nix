{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  mkMultiArchUpdateScript,
  testers,
}:
let
  target =
    if stdenv.hostPlatform.isDarwin then
      "aarch64-apple-darwin"
    else if stdenv.hostPlatform.isAarch64 then
      "aarch64-unknown-linux-gnu"
    else
      "x86_64-unknown-linux-gnu";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "tear";
  version = "0.4.0";

  src = fetchurl {
    url = "https://github.com/anomalyco/tear/releases/download/v${finalAttrs.version}/tear-${finalAttrs.version}-${target}.tar.gz";
    hash =
      {
        x86_64-unknown-linux-gnu = "sha256-LxudEEt/iMQSz9HJAPZdlN+jFUgU7Jeax2latKGUttU=";
        aarch64-unknown-linux-gnu = "sha256-IKNYj6t8Dj53QP+wi4ikmQL/aN8IeWCwdfJFMsnx8iA=";
        aarch64-apple-darwin = "sha256-+3cyUXO4Zgu1OV4N6kEiLUsGXBCdDjheFF+RwEivNg4=";
      }
      .${target};
  };

  sourceRoot = "tear-${finalAttrs.version}-${target}";

  skillSrc = fetchurl {
    url = "https://raw.githubusercontent.com/anomalyco/tear/v${finalAttrs.version}/skills/tear/SKILL.md";
    hash = "sha256-iUeYo0MZ+TYaG3fhpTzY797QZrCaH/vkPtjvqmesX2c=";
  };

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    autoPatchelfHook
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    stdenv.cc.cc.lib
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 tear $out/bin/tear

    mkdir -p $out/share/skills/tear
    install -Dm644 ${finalAttrs.skillSrc} $out/share/skills/tear/SKILL.md

    runHook postInstall
  '';

  passthru = {
    inherit (finalAttrs) skillSrc;
    updateScript = mkMultiArchUpdateScript {
      file = "pkgs/tear/default.nix";
      extraSystems = [
        "aarch64-linux"
        "aarch64-darwin"
      ];
      extraArgs = [ "--subpackage=skillSrc" ];
    };
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
    };
  };

  meta = with lib; {
    description = "Deterministic simulation and model-based testing. Verify your code.";
    homepage = "https://github.com/anomalyco/tear";
    changelog = "https://github.com/anomalyco/tear/releases/tag/v${finalAttrs.version}";
    license = licenses.mit;
    maintainers = [ ];
    mainProgram = "tear";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    sourceProvenance = [ sourceTypes.binaryNativeCode ];
  };
})
