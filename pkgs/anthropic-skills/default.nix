{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (_finalAttrs: {
  pname = "anthropic-skills";
  version = "0-unstable-2026-12-22";

  src = fetchFromGitHub {
    owner = "anthropics";
    repo = "skills";
    rev = "719bc4d770751e89b8937629f83a2f87bcdef070";
    hash = "sha256-xpSuQcB2C81rJ4PZmTVooP7ZImtxVAbYtRzOsiNC2/I=";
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
