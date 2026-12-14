{
  lib,
  stdenv,
  pkg-config,
  ncurses,
  libx11,
  libxft,
  libxrender,
  fontconfig,
  freetype,
  harfbuzz,
}:
stdenv.mkDerivation {
  pname = "st";
  version = "0.8.5-ka";

  src = ../../../suckless/.local/src/st;

  nativeBuildInputs = [
    pkg-config
    ncurses
  ];
  buildInputs = [
    libx11
    libxft
    libxrender
    fontconfig
    freetype
    harfbuzz
  ];

  makeFlags = [
    "PREFIX=$(out)"
    "CC:=$(CC)"
  ];

  installPhase = ''
    runHook preInstall
    mkdir -p $out/share/terminfo
    make install PREFIX=$out TERMINFO=$out/share/terminfo
    runHook postInstall
  '';

  meta = {
    description = "Ka's st build";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "st";
  };
}
