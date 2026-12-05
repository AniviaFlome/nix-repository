{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (_finalAttrs: {
  pname = "anthropic-skills";
  version = "0-unstable-2026-12-04";

  src = fetchFromGitHub {
    owner = "anthropics";
    repo = "skills";
    rev = "c82f95bc9d46711013adb11f692bcd915f559ce0";
    hash = "sha256-nRGOpLtU+chTbXIm5j9nKTLWFhGz4I16NF3f0GAZibU=";
  };

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/share/skills
    for skill in $src/skills/*/; do
      if [[ -f "$skill/SKILL.md" ]]; then
        cp -R "$skill" $out/share/skills/
      fi
    done

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { extraArgs = [ "--version=branch" ]; };

  meta = with lib; {
    description = "Anthropic's official Agent Skills (skill-creator, docx, pdf, pptx, xlsx and more)";
    homepage = "https://github.com/anthropics/skills";
    license = licenses.asl20;
    maintainers = [ ];
    platforms = platforms.all;
  };
})
