{
  lib,
  stdenv,
  fetchurl,
  runCommand,
  makeWrapper,
  wrapGAppsHook4,
  gobject-introspection,
  glib,
  gtk4,
  libadwaita,
  librsvg,
  libx11,
  libxres,
  python3,
  tigervnc,
  xdpyinfo,
  xauth,
  util-linux,
  acl,
  dbus,
  shadow,
  openssl,
  coreutils,
  bash,
  systemd,
  pciutils,
  xdotool,
  xprop,
  xdg-utils,
  desktop-file-utils,
  libnotify,
  testers,
  writeShellScript,
  curl,
  jq,
  gnugrep,
  gnused,
  withPatchedTigervnc ? false,
}:
let
  version = "1.3.2";

  src = fetchurl {
    url = "https://github.com/mikikraw/ReRDP/releases/download/V1.3.2/ReRDP-Release-1.3.2.tar.xz";
    hash = "sha256-/STjuBKKYJ/UXPxOQkk8OOo33TVLl406nwmBMH8nEkM=";
  };

  pythonEnv = python3.withPackages (ps: [ ps.pygobject3 ]);

  cameraPatch =
    runCommand "rerdp-tigervnc-camera.patch"
      {
        inherit src;
      }
      ''
        tar -xOf "$src" --wildcards '*/src/rerdp/data/camera/tigervnc-*-rerdp.patch' > "$out"
        test -s "$out"
      '';

  patchedTigervnc = tigervnc.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ cameraPatch ];
  });

  vncPkg = if withPatchedTigervnc then patchedTigervnc else tigervnc;

  clientPath = lib.makeBinPath [
    vncPkg
    pciutils
    xdotool
    xprop
    xdg-utils
    libnotify
    desktop-file-utils
    coreutils
  ];

  helperPath = lib.makeBinPath [
    vncPkg
    xdpyinfo
    xauth
    util-linux
    acl
    dbus
    shadow
    openssl
    coreutils
    systemd
    desktop-file-utils
    xdg-utils
    bash
  ];

  launcherPath = lib.makeBinPath [
    vncPkg
    xdpyinfo
    xauth
    util-linux
    dbus
    coreutils
    gnugrep
    systemd
    pythonEnv
  ];
in
stdenv.mkDerivation (finalAttrs: {
  pname = "rerdp";
  inherit version src;

  nativeBuildInputs = [
    gobject-introspection
    makeWrapper
    wrapGAppsHook4
  ];

  buildInputs = [
    gtk4
    libadwaita
    librsvg
    pythonEnv
  ];

  dontConfigure = true;
  dontBuild = true;
  dontWrapGApps = true;

  postPatch = ''
    rm -rf src/rerdp/__pycache__ src/rerdp/data/camera/{arch,debian,debian-13,fedora-45,ubuntu}

    substituteInPlace data/org.rerdp.ReRdp.desktop \
      --replace-fail "Exec=/usr/bin/rerdp" "Exec=rerdp"

    substituteInPlace data/org.rerdp.policy \
      --replace-fail "/usr/libexec/rerdp/rerdp-session" "${placeholder "out"}/libexec/rerdp/rerdp-session" \
      --replace-fail "/usr/libexec/rerdp/rerdp-admin" "${placeholder "out"}/libexec/rerdp/rerdp-admin"

    substituteInPlace data/org.rerdp.profiles.policy \
      --replace-fail "/usr/libexec/rerdp/rerdp-profiles" "${placeholder "out"}/libexec/rerdp/rerdp-profiles"

    substituteInPlace src/rerdp/client.py \
      --replace-fail 'LIBEXEC = "/usr/libexec/rerdp"' 'LIBEXEC = "${placeholder "out"}/libexec/rerdp"' \
      --replace-fail '"/usr/bin/rerdp cordial --no-ui"' '"${placeholder "out"}/bin/rerdp cordial --no-ui"' \
      --replace-fail '"/usr/bin/rerdp revo"' '"${placeholder "out"}/bin/rerdp revo"' \
      --replace-fail $'    if os.path.exists(prod) and shutil.which("pkexec") and os.geteuid() != 0:\n        return ["pkexec", prod]' $'    pkexec = "/run/wrappers/bin/pkexec" if os.path.exists("/run/wrappers/bin/pkexec") else shutil.which("pkexec")\n    if os.path.exists(prod) and pkexec and os.geteuid() != 0:\n        return [pkexec, prod]'

    substituteInPlace src/rerdp/helper.py \
      --replace-fail '"/usr/bin/bash"' '"${bash}/bin/bash"' \
      --replace-fail '"/usr/bin/rerdp"' '"${placeholder "out"}/bin/rerdp"' \
      --replace-fail 'run(["useradd", "-m", "-s", "/bin/bash", "-c", MARKER, "--", user])' 'run(["useradd", "-m", "-U", "-s", "/run/current-system/sw/bin/bash", "-c", MARKER, "--", user])' \
      --replace-fail 'f"--gid={user}"' 'f"--gid={gid}"' \
      --replace-fail $'            run(["userdel", "-r", user], check=False)\n            loginhide.unhide(user)' $'            run(["userdel", "-r", user], check=False)\n            if _group_exists(user):\n                run(["groupdel", user], check=False)\n            loginhide.unhide(user)' \
      --replace-fail $'        run(["userdel", "-r", user], check=False)\n        if _user_exists(user):' $'        run(["userdel", "-r", user], check=False)\n        if _group_exists(user):\n            run(["groupdel", user], check=False)\n        if _user_exists(user):' \
      --replace-fail $'def user_process_names(uid):\n    names = set()\n    for pid in live_pids(uid):\n        try:\n            with open(f"/proc/{pid}/comm") as f:\n                names.add(f.read().strip())\n        except OSError:\n            continue\n    return sorted(name for name in names if name)' $'def user_process_names(uid):\n    names = set()\n    for pid in live_pids(uid):\n        try:\n            with open(f"/proc/{pid}/comm") as f:\n                comm = f.read().strip()\n        except OSError:\n            continue\n        if not comm:\n            continue\n        names.add(comm)\n        if comm.startswith("."):\n            try:\n                with open(f"/proc/{pid}/cmdline", "rb") as cf:\n                    arg0 = cf.read().split(b"\\0", 1)[0].decode("utf-8", "replace")\n                base = os.path.basename(arg0)\n                if base.startswith(".") and base.endswith("-wrapped"):\n                    names.add(base[1:-8])\n                elif base:\n                    names.add(base)\n            except OSError:\n                pass\n    return sorted(names)'

    substituteInPlace src/rerdp/installer.py \
      --replace-fail 'PY = "/usr/bin/python3" if os.path.exists("/usr/bin/python3") else sys.executable' 'PY = "${pythonEnv}/bin/python3"'

    substituteInPlace src/rerdp/gui.py \
      --replace-fail '"/usr/bin/rerdp"' '"${placeholder "out"}/bin/rerdp"'

    substituteInPlace src/rerdp/cordial_gui.py \
      --replace-fail '"/usr/bin/rerdp"' '"${placeholder "out"}/bin/rerdp"'

    substituteInPlace src/rerdp/cordial_profiles.py src/rerdp/data/cordial-shortcut.py \
      --replace-fail "Exec=/usr/bin/rerdp" "Exec=${placeholder "out"}/bin/rerdp"

    substituteInPlace src/rerdp/__main__.py \
      --replace-fail 'command = ["/usr/bin/flatpak", "run", "org.vinegarhq.Sober"]' 'command = ["flatpak", "run", "org.vinegarhq.Sober"]' \
      --replace-fail 'os.execv(command[0], command)' 'os.execvp(command[0], command)'

    substituteInPlace src/rerdp/cordial_compat.py \
      --replace-fail 'SPAWN = flatpak_spawn_path() or SPAWN_CANDIDATES[0]' 'SPAWN = flatpak_spawn_path() or "flatpak-spawn"' \
      --replace-fail 'CLI = "/usr/bin/rerdp" if os.path.exists("/usr/bin/rerdp") else sys.executable' 'CLI = "${placeholder "out"}/bin/rerdp"' \
      --replace-fail 'def installed_revo_ids(flatpak="/usr/bin/flatpak"):' $'def installed_revo_ids(flatpak=None):\n    flatpak = flatpak or shutil.which("flatpak") or "flatpak"' \
      --replace-fail 'def installed_revo_id(flatpak="/usr/bin/flatpak"):' $'def installed_revo_id(flatpak=None):\n    flatpak = flatpak or shutil.which("flatpak") or "flatpak"' \
      --replace-fail 'find_library("X11") or "libX11.so.6"' '"${libx11}/lib/libX11.so.6"' \
      --replace-fail 'find_library("XRes") or "libXRes.so.1"' '"${libxres}/lib/libXRes.so.1"' \
      --replace-fail 'if not find_library("XRes"):' 'if not os.path.exists("${libxres}/lib/libXRes.so.1"):' \
      --replace-fail '"/usr/bin/flatpak"' '(shutil.which("flatpak") or "flatpak")' \
      --replace-fail 'exec /usr/bin/flatpak' 'exec /run/current-system/sw/bin/flatpak' \
      --replace-fail '(old or "/usr/bin:/bin")' '(old or "/run/wrappers/bin:/run/current-system/sw/bin")' \
      --replace-fail 'exec /usr/bin/rerdp' 'exec ${placeholder "out"}/bin/rerdp' \
      --replace-fail 'exec /usr/bin/xdg-open' 'exec ${xdg-utils}/bin/xdg-open'

    substituteInPlace src/rerdp/data/sober-window.py \
      --replace-fail 'find_library("X11") or "libX11.so.6"' '"${libx11}/lib/libX11.so.6"'

    substituteInPlace src/rerdp/data/session-launcher.sh \
      --replace-fail 'set -u' $'set -u\nexport PATH="/run/wrappers/bin:${launcherPath}:$PATH:/run/current-system/sw/bin"\nexport GI_TYPELIB_PATH="${glib.out}/lib/girepository-1.0''${GI_TYPELIB_PATH:+:$GI_TYPELIB_PATH}"\nexport XDG_DATA_DIRS="''${XDG_DATA_DIRS:-/run/current-system/sw/share:/nix/var/nix/profiles/default/share}"\nexport XDG_CONFIG_DIRS="''${XDG_CONFIG_DIRS:-/etc/xdg:/run/current-system/sw/etc/xdg}"' \
      --replace-fail '/usr/bin/true' '${coreutils}/bin/true' \
      --replace-fail '/usr/bin/rerdp' '${placeholder "out"}/bin/rerdp'
  '';

  installPhase = ''
        runHook preInstall

        mkdir -p $out/lib/rerdp $out/bin $out/libexec/rerdp
        cp -r src/rerdp $out/lib/rerdp/rerdp
        cp VERSION $out/lib/rerdp/VERSION

        ${lib.optionalString withPatchedTigervnc ''
          mkdir -p $out/lib/rerdp/rerdp/data/camera/nixos
          ln -s ${patchedTigervnc}/bin/Xvnc $out/lib/rerdp/rerdp/data/camera/nixos/Xvnc
          ln -s ${patchedTigervnc}/bin/vncviewer $out/lib/rerdp/rerdp/data/camera/nixos/vncviewer
        ''}

        cat > $out/bin/rerdp <<EOF
    #!${pythonEnv}/bin/python3
    import sys
    sys.path.insert(0, "$out/lib/rerdp")
    from rerdp.__main__ import main
    main()
    EOF
        chmod 755 $out/bin/rerdp

        for role in session admin profiles; do
          cat > "$out/libexec/rerdp/rerdp-$role" <<EOF
    #!${pythonEnv}/bin/python3 -I
    import os
    import sys
    os.environ["PATH"] = "/run/wrappers/bin:${helperPath}:/run/current-system/sw/bin:" + os.environ.get("PATH", "")
    sys.path.insert(0, "$out/lib/rerdp")
    from rerdp.helper import main
    sys.exit(main(role="$role"))
    EOF
          chmod 755 "$out/libexec/rerdp/rerdp-$role"
        done

        install -Dm644 data/org.rerdp.ReRdp.desktop $out/share/applications/org.rerdp.ReRdp.desktop
        install -Dm644 data/org.rerdp.ReRdp.svg $out/share/icons/hicolor/scalable/apps/org.rerdp.ReRdp.svg
        install -Dm644 data/org.rerdp.policy $out/share/polkit-1/actions/org.rerdp.policy
        install -Dm644 data/org.rerdp.profiles.policy $out/share/polkit-1/actions/org.rerdp.profiles.policy

        runHook postInstall
  '';

  preFixup = ''
    wrapProgram "$out/bin/rerdp" \
      "''${gappsWrapperArgs[@]}" \
      --prefix PATH : "/run/wrappers/bin:${clientPath}"
  '';

  passthru = {
    updateScript = writeShellScript "update-rerdp" ''
      set -euo pipefail

      auth_args=()
      token="''${GITHUB_TOKEN:-''${GH_TOKEN:-}}"
      if [ -n "$token" ]; then
        auth_args=(-H "Authorization: Bearer $token")
      fi

      match=$(
        ${lib.getExe curl} -fsSL "''${auth_args[@]}" \
          "https://api.github.com/repos/mikikraw/ReRDP/releases?per_page=30" \
        | ${lib.getExe jq} -r '
            .[]
            | select((.draft | not) and (.prerelease | not))
            | .assets[]
            | select(.name | test("^ReRDP-Release-[0-9.]+\\.tar\\.(gz|xz)$"))
            | "\(.name | capture("^ReRDP-Release-(?<v>[0-9.]+)\\.tar\\.(gz|xz)$").v)\t\(.browser_download_url)"
          ' \
        | ${coreutils}/bin/sort -t$'\t' -k1,1V \
        | ${coreutils}/bin/tail -n 1
      )

      if [ -z "$match" ]; then
        echo "No release tarball asset found in recent ReRDP releases" >&2
        exit 1
      fi

      IFS=$'\t' read -r new_version new_url <<<"$match"
      old_version="''${UPDATE_NIX_OLD_VERSION:-}"

      if [ "$new_version" = "$old_version" ]; then
        echo "rerdp is already at the latest version ($old_version)"
        exit 0
      fi

      if [ -n "$old_version" ] && [ "$(printf '%s\n%s\n' "$old_version" "$new_version" | ${coreutils}/bin/sort -V | ${coreutils}/bin/tail -n 1)" = "$old_version" ]; then
        echo "Skipping rerdp: newest release asset ($new_version) is older than current ($old_version)"
        exit 0
      fi

      raw_hash=$(nix-prefetch-url --type sha256 "$new_url")
      sri_hash=$(nix-hash --to-sri --type sha256 "$raw_hash")

      file="pkgs/rerdp/default.nix"
      ${lib.getExe gnused} -i \
        -e "s|version = \"[^\"]*\";|version = \"$new_version\";|" \
        -e "s|url = \"https://github.com/mikikraw/ReRDP/releases/download/[^\"]*\";|url = \"$new_url\";|g" \
        -e "s|hash = \"[^\"]*\";|hash = \"$sri_hash\";|g" \
        "$file"
    '';
    tests.version = testers.testVersion {
      package = finalAttrs.finalPackage;
      command = "rerdp version";
    };
  };

  meta = {
    description = "Run multiple local Linux desktop sessions in separate TigerVNC windows over local Unix sockets";
    homepage = "https://github.com/mikikraw/ReRDP";
    license = {
      fullName = "PolyForm Noncommercial License 1.0.0";
      spdxId = "PolyForm-Noncommercial-1.0.0";
      url = "https://polyformproject.org/licenses/noncommercial/1.0.0";
      free = false;
      redistributable = true;
    };
    platforms = lib.platforms.linux;
    mainProgram = "rerdp";
    maintainers = [ ];
  };
})
