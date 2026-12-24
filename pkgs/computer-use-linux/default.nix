{
  lib,
  stdenv,
  fetchurl,
  fetchFromGitHub,
  autoPatchelfHook,
  makeWrapper,
  ydotool,
  wtype,
  xdotool,
  xprop,
  xwininfo,
  mkMultiArchUpdateScript,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "computer-use-linux";
  version = "0.7.75";

  src =
    let
      arch =
        if stdenv.hostPlatform.isAarch64 then "aarch64-unknown-linux-gnu" else "x86_64-unknown-linux-gnu";
      hashes = {
        x86_64-unknown-linux-gnu = "sha256-lD2Pcf6BIL+ZHy5+f2vRws8gIxVXO9rqMQs7BhbBFv4=";
        aarch64-unknown-linux-gnu = "sha256-fdF+kiQzVsQzjOx1NfGCKQIPEPtJZ0HgiHRLMFBgB60=";
      };
    in
    fetchurl {
      url = "https://github.com/agent-sh/computer-use-linux/releases/download/v${finalAttrs.version}/computer-use-linux-${arch}";
      hash = hashes.${arch};
      name = "computer-use-linux";
    };

  cosmicSrc =
    let
      arch =
        if stdenv.hostPlatform.isAarch64 then "aarch64-unknown-linux-gnu" else "x86_64-unknown-linux-gnu";
      hashes = {
        x86_64-unknown-linux-gnu = "sha256-tGNT0jl/HPhrfAA8+/KoaX7EvOLTDfgdv596z+/3VTY=";
        aarch64-unknown-linux-gnu = "sha256-5QE7utQjWzV71yh4rs60duLaG3CSb4wGPcTs805sJyI=";
      };
    in
    fetchurl {
      url = "https://github.com/agent-sh/computer-use-linux/releases/download/v${finalAttrs.version}/computer-use-linux-cosmic-${arch}";
      hash = hashes.${arch};
      name = "computer-use-linux-cosmic";
    };

  dontUnpack = true;

  skillSrc = fetchFromGitHub {
    owner = "agent-sh";
    repo = "computer-use-linux";
    rev = "v${finalAttrs.version}";
    hash = "sha256-WcVp6Xaa++H+N4IAYnlx/jENoOyPwCgdk6zA98beqv0=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    stdenv.cc.cc.lib
  ];

  installPhase = ''
    runHook preInstall

    install -Dm755 $src $out/bin/computer-use-linux
    install -Dm755 ${finalAttrs.cosmicSrc} $out/bin/computer-use-linux-cosmic

    wrapProgram $out/bin/computer-use-linux \
      --prefix PATH : "${
        lib.makeBinPath [
          ydotool
          wtype
          xdotool
          xprop
          xwininfo
        ]
      }"

    mkdir -p $out/share/skills/${finalAttrs.pname}
    cp -R "$skillSrc/skills/computer-use-linux" $out/share/skills/${finalAttrs.pname}/

    runHook postInstall
  '';

  passthru = {
    inherit (finalAttrs) cosmicSrc skillSrc;
    updateScript = mkMultiArchUpdateScript {
      file = "pkgs/computer-use-linux/default.nix";
      extraSystems = [ "aarch64-linux" ];
      extraArgs = [
        "--subpackage=cosmicSrc"
        "--subpackage=skillSrc"
      ];
      extraSystemAttrs = [ "cosmicSrc" ];
    };
  };

  meta = with lib; {
    description = "Linux desktop control over MCP — accessibility tree, window targeting, screenshots, and input";
    homepage = "https://github.com/agent-sh/computer-use-linux";
    changelog = "https://github.com/agent-sh/computer-use-linux/releases/tag/v${finalAttrs.version}";
    license = licenses.mit;
    maintainers = [ ];
    mainProgram = "computer-use-linux";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    sourceProvenance = [ sourceTypes.binaryNativeCode ];
  };
})
