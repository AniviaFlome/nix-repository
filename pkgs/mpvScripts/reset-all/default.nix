{
  lib,
  buildLua,
  fetchFromGitHub,
  nix-update-script,
}:

buildLua {
  pname = "reset-all";
  version = "0-unstable-2026-12-10";

  src = fetchFromGitHub {
    owner = "v-amorim";
    repo = "moonlight-mpv";
    rev = "267bb1edecf9988a22a607fa109fc1e9043b4b03";
    hash = "sha256-pSQ9nlbKpSPxKkPbr2Xg7wSvu9z/QK0jzn097XDD3Go=";
  };

  installPhase = ''
    runHook preInstall
    install -D -m644 portable_config/scripts/reset-all.lua $out/share/mpv/scripts/reset-all.lua
    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = {
    description = "Puts mpv playback back to a fresh-start state without reloading the file";
    homepage = "https://github.com/v-amorim/moonlight-mpv";
    license = lib.licenses.unfree;
    maintainers = [ ];
  };
}
