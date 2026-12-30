{ lib
, stdenv
, fetchurl
, makeWrapper
, makeDesktopItem
, copyDesktopItems
, winePackages
  # Not called "wine", or callPackage would fill in the stable 11.0.
, winePackage ? (if lib.versionAtLeast winePackages.stable.version "11.21" then winePackages.stable else winePackages.unstable)
, coreutils
, findutils
, gnugrep
, gnused
, libnotify
, p7zip
, util-linux
, xdotool
  # Where the game is kept, e.g. "$HOME/Games/FreddyInSpace2".
  # null: ~/.local/share/freddy-in-space-2
, gameFolder ? null
}:

let
  # Only its d3d9.dll, for 32-bit programs
  dxvk = fetchurl {
    url = "https://github.com/doitsujin/dxvk/releases/download/v2.7.1/dxvk-2.7.1.tar.gz";
    hash = "sha256-2Fznx59X7NdlqqG55wB8uHXm/en20zHfeZvOc9UTzoc=";
  };

  wrapperArgs = [
    "--set" "FREDDYINSPACE2_PACKAGED" "1"
    "--prefix" "PATH" ":" (lib.makeBinPath [
      winePackage coreutils findutils gnugrep gnused libnotify p7zip util-linux xdotool
    ])
  ] ++ lib.optionals (gameFolder != null) [
    # Double quotes, so that $HOME in it works.
    "--run" ''export FREDDYINSPACE2_DIR="''${FREDDYINSPACE2_DIR:-${gameFolder}}"''
  ];
in
stdenv.mkDerivation {
  pname = "freddy-in-space-2";
  version = "1.0.0";

  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [ ./freddy-in-space-2 ./icon.png ];
  };

  nativeBuildInputs = [ makeWrapper copyDesktopItems ];
  dontConfigure = true;
  dontBuild = true;

  desktopItems = [
    (makeDesktopItem {
      name = "freddy-in-space-2";
      desktopName = "Freddy in Space 2";
      comment = "Freddy with a very large gun";
      exec = "freddy-in-space-2";
      icon = "freddy-in-space-2";
      categories = [ "Game" ];
      startupWMClass = "freddy in space 2.exe";
    })
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 freddy-in-space-2 $out/bin/freddy-in-space-2
    install -Dm644 icon.png $out/share/icons/hicolor/256x256/apps/freddy-in-space-2.png
    mkdir -p $out/share/freddy-in-space-2
    tar -xzf ${dxvk} -C $out/share/freddy-in-space-2 --strip-components=2 dxvk-2.7.1/x32/d3d9.dll
    runHook postInstall
  '';

  postFixup = ''
    wrapProgram $out/bin/freddy-in-space-2 ${lib.escapeShellArgs wrapperArgs} --set FREDDYINSPACE2_DXVK $out/share/freddy-in-space-2/d3d9.dll
  '';

  meta = {
    description = "Setup and launcher for Freddy in Space 2 (2019) with Wine; the game itself is not included";
    homepage = "https://github.com/KaleniG/freddy-in-space-2";
    license = lib.licenses.mit;
    mainProgram = "freddy-in-space-2";
    platforms = [ "x86_64-linux" ];
  };
}
