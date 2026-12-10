{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  mkMultiArchUpdateScript,
  testers,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "browse";
  version = "0.4.0";

  # Upstream ships the Rust binary as per-platform npm packages
  # (@opencode/browse-<target> holding bin/browse); the main
  # @opencode/browse tarball is only a Node launcher, so fetch the
  # platform tarball directly instead.
  src =
    let
      target =
        if stdenv.hostPlatform.isDarwin then
          "darwin-arm64"
        else if stdenv.hostPlatform.isAarch64 then
          "linux-arm64"
        else
          "linux-x64";
      hashes = {
        linux-x64 = "sha256-f5tCZqhUKBFMmkBffFPqsVnyxZMMgW+/279aj51SGYY=";
        linux-arm64 = "sha256-CVZS+TJbaQEUQbDWGzMEYrp170jKNDdCI0Y2/dw4YZI=";
        darwin-arm64 = "sha256-ccyb43WD8KYodZvcEZ91NOEOAQZxtHRJ375KwAsUzSA=";
      };
    in
    fetchurl {
      url = "https://registry.npmjs.org/@opencode/browse-${target}/-/browse-${target}-${finalAttrs.version}.tgz";
      hash = hashes.${target};
    };

  sourceRoot = "package";

  nativeBuildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    autoPatchelfHook
  ];

  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [
    stdenv.cc.cc.lib
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 bin/browse $out/bin/browse

    runHook postInstall
  '';

  passthru = {
    updateScript = mkMultiArchUpdateScript {
      file = "pkgs/browse/default.nix";
      extraSystems = [
        "aarch64-linux"
        "aarch64-darwin"
      ];
    };
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
    };
  };

  meta = with lib; {
    description = "Let your AI agents use your real browser: an MCP server and a Chromium extension";
    homepage = "https://github.com/anomalyco/browse";
    changelog = "https://github.com/anomalyco/browse/releases/tag/v${finalAttrs.version}";
    license = licenses.mit;
    maintainers = [ ];
    mainProgram = "browse";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
      "aarch64-darwin"
    ];
    sourceProvenance = [ sourceTypes.binaryNativeCode ];
  };
})
