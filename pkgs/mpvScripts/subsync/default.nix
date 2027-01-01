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
  version = "0-unstable-2026-12-31";

  src = fetchFromGitHub {
    owner = "AniviaFlome";
    repo = "mpv-scripts";
    rev = "7d189ee0abbc817802c103984b337fb678313f6c";
    hash = "sha256-JOpj1+h16CbvKvmVQ1TVBu17Ms0qiP4sZuZi3toa8GI=";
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
