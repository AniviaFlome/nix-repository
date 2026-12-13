{
  lib,
  rustPlatform,
  fetchFromGitHub,
  makeWrapper,
  ffmpeg,
  testers,
  nix-update-script,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "alass";
  version = "2.0.0";

  src = fetchFromGitHub {
    owner = "kaegi";
    repo = "alass";
    tag = "v${finalAttrs.version}";
    hash = "sha256-q1IV9TtmznpR7RO75iN0p16nmTja5ADWqFj58EOPWvU=";
  };

  cargoHash = "sha256-hjAFoG26KCBEd+es4H8xubR/pJwkPr4KyJFm+PhaeSI=";

  nativeBuildInputs = [ makeWrapper ];

  cargoBuildFlags = [
    "-p"
    "alass-cli"
  ];

  postInstall = ''
    wrapProgram $out/bin/alass-cli \
      --prefix PATH : ${lib.makeBinPath [ ffmpeg ]}
  '';

  passthru = {
    updateScript = nix-update-script { };
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
    };
  };

  meta = {
    description = "Automatic Language-Agnostic Subtitle Synchronization";
    homepage = "https://github.com/kaegi/alass";
    license = lib.licenses.gpl3Only;
    maintainers = [ ];
    mainProgram = "alass-cli";
  };
})
