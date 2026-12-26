{
  pkgs ? import <nixpkgs> { },
}:

let
  alass = pkgs.callPackage ./pkgs/alass { };
  hyprism-unwrapped = pkgs.callPackage ./pkgs/hyprism/unwrapped.nix { };
  mkMultiArchUpdateScript = pkgs.callPackage ./scripts/multi-arch-update-script.nix { };
  suba = pkgs.callPackage ./pkgs/suba { };
in
{
  modules = import ./modules;
  overlays = import ./overlays;

  inherit alass suba;

  proton-cachyos = pkgs.callPackage ./pkgs/proton-cachyos { };
  waha-tui = pkgs.callPackage ./pkgs/waha-tui { };
  waytator = pkgs.callPackage ./pkgs/waytator { };
  torrra = pkgs.callPackage ./pkgs/torrra { };
  turkanime-cli = pkgs.callPackage ./pkgs/turkanime-cli { };
  anitr-cli = pkgs.callPackage ./pkgs/anitr-cli { };
  turkanime-gui = pkgs.callPackage ./pkgs/turkanime-gui { };
  nativecookie = pkgs.callPackage ./pkgs/nativecookie { };
  osu-beatmap-manager = pkgs.callPackage ./pkgs/osu-beatmap-manager { };
  boson = pkgs.callPackage ./pkgs/boson { };
  cake-wallet = pkgs.callPackage ./pkgs/cake-wallet { };
  gdk-proton = pkgs.callPackage ./pkgs/gdk-proton { };
  soda = pkgs.callPackage ./pkgs/soda { };
  protosoda = pkgs.callPackage ./pkgs/protosoda { };
  getcomics-downloader = pkgs.callPackage ./pkgs/getcomics-downloader { };
  handy = pkgs.callPackage ./pkgs/handy { };
  inherit hyprism-unwrapped;
  hyprism = pkgs.callPackage ./pkgs/hyprism {
    inherit hyprism-unwrapped;
  };
  artcnn = pkgs.callPackage ./pkgs/artcnn { };
  fallin = pkgs.callPackage ./pkgs/fallin { };
  adore = pkgs.callPackage ./pkgs/adore { };
  crankshaft = pkgs.callPackage ./pkgs/crankshaft { };
  motrix-beta = pkgs.callPackage ./pkgs/motrix-beta { inherit mkMultiArchUpdateScript; };
  bloomeetunes = pkgs.callPackage ./pkgs/bloomeetunes { };
  amplitude-soundboard = pkgs.callPackage ./pkgs/amplitude-soundboard { };
  cmdui = pkgs.callPackage ./pkgs/cmdui { };
  vice-clipper = pkgs.callPackage ./pkgs/vice-clipper { };
  agent-workspace-linux = pkgs.callPackage ./pkgs/agent-workspace-linux {
    inherit mkMultiArchUpdateScript;
  };
  computer-use-linux = pkgs.callPackage ./pkgs/computer-use-linux {
    inherit mkMultiArchUpdateScript;
  };
  zapfast = pkgs.callPackage ./pkgs/zapfast { inherit mkMultiArchUpdateScript; };
  mobile-mcp = pkgs.callPackage ./pkgs/mobile-mcp { };
  chronicle = pkgs.callPackage ./pkgs/chronicle { };
  reddit-mcp-buddy = pkgs.callPackage ./pkgs/reddit-mcp-buddy { };
  rerdp = pkgs.callPackage ./pkgs/rerdp { };
  impeccable = pkgs.callPackage ./pkgs/impeccable { };
  caveman-skills = pkgs.callPackage ./pkgs/caveman-skills { };
  matt-pocock-skills = pkgs.callPackage ./pkgs/matt-pocock-skills { };
  anthropic-skills = pkgs.callPackage ./pkgs/anthropic-skills { };
  i-have-adhd = pkgs.callPackage ./pkgs/i-have-adhd { };
  nuvio = pkgs.callPackage ./pkgs/nuvio { };
  dota2-rpc-client = pkgs.callPackage ./pkgs/dota2-rpc-client { };
  agent-device = pkgs.callPackage ./pkgs/agent-device { };
  browse = pkgs.callPackage ./pkgs/browse { inherit mkMultiArchUpdateScript; };
  tear = pkgs.callPackage ./pkgs/tear { inherit mkMultiArchUpdateScript; };
  nectarlink = pkgs.callPackage ./pkgs/nectarlink { };
  anx-reader = pkgs.callPackage ./pkgs/anx-reader { };
  artemis = pkgs.callPackage ./pkgs/artemis { };
  bloodshot = pkgs.callPackage ./pkgs/bloodshot { inherit mkMultiArchUpdateScript; };

  mpvScripts =
    let
      callMpvScript =
        path:
        pkgs.callPackage path {
          inherit (pkgs.mpvScripts) buildLua;
        };
    in
    {
      mpv-translate = callMpvScript ./pkgs/mpvScripts/mpv-translate;
      anilist-updater = callMpvScript ./pkgs/mpvScripts/anilist-updater;
      reset-all = callMpvScript ./pkgs/mpvScripts/reset-all;
      subtitle-sync = callMpvScript ./pkgs/mpvScripts/subtitle-sync;
      subtitle-translate = callMpvScript ./pkgs/mpvScripts/subtitle-translate;
      whisper-subs = callMpvScript ./pkgs/mpvScripts/whisper-subs;
      cheatsheet = callMpvScript ./pkgs/mpvScripts/cheatsheet;
      file-browser = callMpvScript ./pkgs/mpvScripts/file-browser;
      keybind-visualizer = callMpvScript ./pkgs/mpvScripts/keybind-visualizer;
      sub-seek = callMpvScript ./pkgs/mpvScripts/sub-seek;
      subsync = pkgs.callPackage ./pkgs/mpvScripts/subsync {
        inherit (pkgs.mpvScripts) buildLua;
        inherit alass suba;
      };
    };
}
