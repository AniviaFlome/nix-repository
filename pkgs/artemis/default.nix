{
  lib,
  python3Packages,
  fetchFromGitHub,
  buildNpmPackage,
  nodejs_24,
  android-tools,
  scrcpy,
  ffmpeg,
  runCommand,
  nix-update-script,
}:

let
  uiautomator2 = python3Packages.buildPythonPackage rec {
    pname = "uiautomator2";
    version = "3.15.3";
    pyproject = true;

    src = python3Packages.fetchPypi {
      inherit pname version;
      hash = "sha256-Gg21q7T2My0nzf7DuBZcm4MeEfdvAAlvZFVeSzBZ2vU=";
    };

    env.SETUPTOOLS_SCM_PRETEND_VERSION = version;

    build-system = with python3Packages; [
      hatchling
      hatch-vcs
    ];

    dependencies = with python3Packages; [
      adbutils
      click
      lxml
      pillow
      requests
      retry2
    ];

    doCheck = false;
    pythonImportsCheck = [ "uiautomator2" ];

    meta = {
      description = "Python wrapper for Android UiAutomator2";
      homepage = "https://github.com/openatx/uiautomator2";
      license = lib.licenses.mit;
      maintainers = [ ];
    };
  };

  mcp1 = python3Packages.buildPythonPackage rec {
    pname = "mcp";
    version = "1.30.0";
    pyproject = true;

    src = python3Packages.fetchPypi {
      inherit pname version;
      hash = "sha256-RFQUYl/OXClfqlBbsRus7OZhq29AKNV8k121eCC3o+Q=";
    };

    env.UV_DYNAMIC_VERSIONING_BYPASS = version;

    build-system = with python3Packages; [
      hatchling
      uv-dynamic-versioning
    ];

    dependencies =
      with python3Packages;
      [
        anyio
        httpx
        httpx-sse
        jsonschema
        pydantic
        pydantic-settings
        pyjwt
        python-multipart
        sse-starlette
        starlette
        typing-extensions
        typing-inspection
        uvicorn
      ]
      ++ python3Packages.pyjwt.optional-dependencies.crypto;

    doCheck = false;
    pythonImportsCheck = [ "mcp.server.fastmcp" ];

    meta = {
      description = "Model Context Protocol SDK (v1.x compatibility pin for artemis)";
      homepage = "https://github.com/modelcontextprotocol/python-sdk";
      license = lib.licenses.mit;
      maintainers = [ ];
    };
  };
in
python3Packages.buildPythonApplication (finalAttrs: {
  pname = "artemis";
  version = "0-unstable-2026-09-29";
  pyproject = true;

  src = fetchFromGitHub {
    owner = "google";
    repo = "artemis";
    rev = "351ca8422f7b5b54e80a9c1ce03a222e02415b6b";
    hash = "sha256-wbB2tZ9/QfKTR2FtXuyQNkB3nBpLmoYWrCYf/lCVXRQ=";
  };

  artemisClient = python3Packages.buildPythonPackage {
    pname = "artemis-client";
    version = "0.1.0";
    pyproject = true;

    inherit (finalAttrs) src;
    sourceRoot = "${finalAttrs.src.name}/packages/artemis-client";

    build-system = [ python3Packages.setuptools ];

    doCheck = false;
    pythonImportsCheck = [ "artemis_client" ];

    meta = {
      description = "Zero-runtime-dependency Python client for a remote Artemis host";
      homepage = "https://github.com/google/artemis";
      license = lib.licenses.asl20;
      maintainers = [ ];
    };
  };

  showcaseUi = buildNpmPackage {
    pname = "artemis-showcase-ui";
    inherit (finalAttrs) version src;
    sourceRoot = "${finalAttrs.src.name}/apps/showcase_ui";

    nodejs = nodejs_24;
    npmDepsHash = "sha256-ePlGYp0z+EqrzKsd2zunETi7lE6MMOIm2czts9n9dzU=";

    env.NG_CLI_ANALYTICS = "false";

    postPatch = ''
      substituteInPlace angular.json \
        --replace-fail \
          '"outputHashing": "all"' \
          '"outputHashing": "all", "optimization": { "fonts": false }'
    '';

    installPhase = ''
      runHook preInstall

      cp -r dist/frontend/browser $out

      runHook postInstall
    '';
  };

  env.USE_CYTHON = "0";

  build-system = with python3Packages; [
    setuptools
    cython
  ];

  pythonRemoveDeps = [
    "langchain-mcp-adapters"
    "langchain-google-vertexai"
  ];

  dependencies = [
    finalAttrs.artemisClient
    uiautomator2
    mcp1
  ]
  ++ (with python3Packages; [
    langgraph
    langchain
    langchain-core
    langchain-community
    google-genai
    langchain-google-genai
    langchain-openai
    langchain-anthropic
    pydantic
    pydantic-settings
    python-dotenv
    jinja2
    typing-extensions
    adbutils
    typer
    rich
    inquirer
    colorama
    fastapi
    uvicorn
    httpx
    requests
    websockets
    sseclient-py
    pillow
    opencv-python
    imageio-ffmpeg
    matplotlib
    numpy
    scipy
    psutil
    retry
    posthog
    uuid-utils
    jupyter-client
    ipykernel
  ])
  ++ python3Packages.uvicorn.optional-dependencies.standard;

  postPatch = ''
    substituteInPlace artemis/runtime/helper_manager.py \
      --replace-fail \
        'Path(__file__).resolve().parent.parent.parent / "packages" / "artemis-accessibility-helper"' \
        "Path(\"$out/share/artemis/artemis-accessibility-helper\")"
  '';

  preBuild = ''
    mkdir -p apps/showcase_ui/dist/frontend
    cp -r ${finalAttrs.showcaseUi} apps/showcase_ui/dist/frontend/browser
  '';

  postInstall = ''
    install -Dm644 packages/artemis-accessibility-helper/ArtemisAccessibilityHelper.apk \
      $out/share/artemis/artemis-accessibility-helper/ArtemisAccessibilityHelper.apk
    install -Dm644 packages/artemis-accessibility-helper/helper_manifest.json \
      $out/share/artemis/artemis-accessibility-helper/helper_manifest.json
  '';

  makeWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [
      android-tools
      scrcpy
      ffmpeg
    ])
  ];

  doCheck = false;

  postFixup = ''
    export HOME=$(mktemp -d)
  '';

  pythonImportsCheck = [
    "artemis"
    "artemis_client"
    "mcp_server"
  ];

  passthru = {
    inherit (finalAttrs) showcaseUi;
    updateScript = nix-update-script {
      extraArgs = [
        "--version=branch"
        "--subpackage=showcaseUi"
      ];
    };
    tests.cli = runCommand "${finalAttrs.pname}-cli-test" { } ''
      export HOME=$(mktemp -d)
      ${lib.getExe finalAttrs.finalPackage} --version | grep -q "Artemis"
      ${lib.getExe finalAttrs.finalPackage} --help | grep -q "mcp"
      touch $out
    '';
  };

  meta = {
    description = "Autonomous AI assistant and MCP server for Android automation";
    homepage = "https://github.com/google/artemis";
    license = lib.licenses.asl20;
    maintainers = [ ];
    mainProgram = "artemis";
  };
})
