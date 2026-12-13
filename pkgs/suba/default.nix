{
  lib,
  python3Packages,
  fetchFromGitHub,
  ffmpeg,
  nix-update-script,
  withWhisper ? false,
}:

python3Packages.buildPythonApplication (finalAttrs: {
  pname = "suba";
  version = "0.8.3";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "xy3";
    repo = "suba";
    tag = "v${finalAttrs.version}";
    hash = "sha256-c0T2jYajlHSY3D7RzyyAZ/baqMLZe01SF228zqsXHkM=";
  };

  postPatch = ''
    substituteInPlace pyproject.toml \
      --replace-fail '"webrtcvad-wheels"' '"webrtcvad"'
  '';

  build-system = [ python3Packages.hatchling ];

  dependencies =
    with python3Packages;
    [
      numpy
      webrtcvad
      av
    ]
    ++ lib.optional withWhisper openai-whisper;

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ ffmpeg ])
  ];

  doCheck = false;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Fix out-of-sync subtitles automatically with speech-timing alignment and Whisper";
    homepage = "https://github.com/xy3/suba";
    license = lib.licenses.asl20;
    maintainers = [ ];
    mainProgram = "suba";
  };
})
