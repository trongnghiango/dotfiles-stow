{
  lib,
  stdenv,
  pkg-config,
  libx11,
  libxinerama,
  libxft,
  libxrender,
  xcbutil,
  xcbutilwm,
  xcbutilimage,
  imlib2,
  freetype,
  fontconfig,
}:
stdenv.mkDerivation {
  pname = "dwm";
  version = "6.8-ka";

  src = ../../../suckless/.local/src/dwm;

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    libx11
    libxinerama
    libxft
    libxrender
    xcbutil
    xcbutilwm
    xcbutilimage
    imlib2
    freetype
    fontconfig
  ];

  makeFlags = [
    "PREFIX=$(out)"
    "CC:=$(CC)"
  ];

  meta = {
    description = "Ka's dwm build";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "dwm";
  };
}
