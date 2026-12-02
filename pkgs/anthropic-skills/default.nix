{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (_finalAttrs: {
  pname = "anthropic-skills";
  version = "0-unstable-2026-12-01";

  src = fetchFromGitHub {
    owner = "anthropics";
    repo = "skills";
    rev = "6e83444ffacecd38b93d1be8381967de84a427f6";
    hash = "sha256-px3KMfWa5pJ5FhlQPANn7wN17Fk5kKzk/SjuBwoU7iU=";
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
