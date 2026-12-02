{
  lib,
  stdenv,
  fetchurl,
  fetchFromGitHub,
  autoPatchelfHook,
  makeWrapper,
  libxkbcommon,
  wayland,
  libglvnd,
  vulkan-loader,
  libxcb,
  xvfb,
  xorg-server,
  xauth,
  xdpyinfo,
  xprop,
  xwininfo,
  openbox,
  xdotool,
  ffmpeg,
  imagemagick,
  xclip,
  bubblewrap,
  mkMultiArchUpdateScript,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "agent-workspace-linux";
  version = "0.6.6";

  src =
    let
      arch =
        if stdenv.hostPlatform.isAarch64 then "aarch64-unknown-linux-gnu" else "x86_64-unknown-linux-gnu";
      hashes = {
        x86_64-unknown-linux-gnu = "sha256-lfcgFomTs8DI1PlSXi5cuDORP7MNPbmt2EA+mCyK1ik=";
        aarch64-unknown-linux-gnu = "sha256-JZron9lQEkQtAJpziEkx0T2HniwhIGFW+05gE2Nxy5U=";
      };
    in
    fetchurl {
      url = "https://github.com/agent-sh/agent-workspace-linux/releases/download/v${finalAttrs.version}/agent-workspace-linux-${arch}";
      hash = hashes.${arch};
    };

  dontUnpack = true;

  skillSrc = fetchFromGitHub {
    owner = "agent-sh";
    repo = "agent-workspace-linux";
    rev = "v${finalAttrs.version}";
    hash = "sha256-4tr06joiXE0iJ6ym9bwX/Sp3pqUTBSHW8ntaOEb+rCQ=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    libxkbcommon
    stdenv.cc.cc.lib
    libxcb
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 $src $out/bin/agent-workspace-linux

    wrapProgram $out/bin/agent-workspace-linux \
      --prefix PATH : "${
        lib.makeBinPath [
          xvfb
          xorg-server
          xauth
          xdpyinfo
          xprop
          xwininfo
          openbox
          xdotool
          ffmpeg
          imagemagick
          xclip
          bubblewrap
        ]
      }" \
      --prefix LD_LIBRARY_PATH : "${
        lib.makeLibraryPath [
          wayland
          libxkbcommon
          libglvnd
          vulkan-loader
        ]
      }"

    mkdir -p $out/share/skills/${finalAttrs.pname}
    cp -R "$skillSrc/skills/agent-workspace-linux" $out/share/skills/${finalAttrs.pname}/

    runHook postInstall
  '';

  passthru = {
    inherit (finalAttrs) skillSrc;
    updateScript = mkMultiArchUpdateScript {
      file = "pkgs/agent-workspace-linux/default.nix";
      extraSystems = [ "aarch64-linux" ];
      extraArgs = [ "--subpackage=skillSrc" ];
    };
  };

  meta = with lib; {
    description = "Isolated Linux desktop workspaces for AI agents";
    homepage = "https://github.com/agent-sh/agent-workspace-linux";
    changelog = "https://github.com/agent-sh/agent-workspace-linux/releases/tag/v${finalAttrs.version}";
    license = licenses.mit;
    maintainers = [ ];
    mainProgram = "agent-workspace-linux";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    sourceProvenance = [ sourceTypes.binaryNativeCode ];
  };
})
