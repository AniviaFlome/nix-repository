{
  lib,
  buildLua,
  fetchFromGitHub,
  ffmpeg,
  alass,
  suba,
  ffsubsync,
  nix-update-script,
  withSuba ? true,
  withAlass ? true,
  withFfsubsync ? true,
}:

buildLua {
  pname = "subsync";
  version = "0-unstable-2026-12-30";

  src = fetchFromGitHub {
    owner = "AniviaFlome";
    repo = "mpv-scripts";
    rev = "41a717834f37e67d376cc01c83881cc2c433e5c7";
    hash = "sha256-4PRjSWc9jsH9zCkYsA7hp4qW5z+yNiHjar6BQ5lsG0I=";
  };

  runtime-dependencies =
    lib.optional withSuba suba ++ lib.optional withAlass alass ++ lib.optional withFfsubsync ffsubsync;

  installPhase = ''
    runHook preInstall
    install -Dm644 subsync/*.lua -t $out/share/mpv/scripts/subsync
    substituteInPlace $out/share/mpv/scripts/subsync/main.lua \
      ${lib.optionalString withSuba ''--replace-fail 'suba_path = "suba",' 'suba_path = "${lib.getExe suba}",' \''}
      ${lib.optionalString withAlass ''--replace-fail 'alass_path = "",' 'alass_path = "${lib.getExe alass}",' \''}
      ${lib.optionalString withFfsubsync ''--replace-fail 'ffsubsync_path = "ffsubsync",' 'ffsubsync_path = "${lib.getExe ffsubsync}",' \''}
      --replace-fail 'ffmpeg_path = "ffmpeg",' 'ffmpeg_path = "${lib.getExe ffmpeg}",'
    runHook postInstall
  '';

  passthru = {
    scriptName = "subsync";
    updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };
  };

  meta = {
    description = "Multi-backend subtitle synchronizer for mpv with an interactive ASS OSD overlay GUI";
    homepage = "https://github.com/AniviaFlome/mpv-scripts/tree/main/subsync";
    license = lib.licenses.mit;
    maintainers = [ ];
  };
}
