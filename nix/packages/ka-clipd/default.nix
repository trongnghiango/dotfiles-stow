{
  lib,
  stdenv,
  pkg-config,
  libx11,
  libxfixes,
}:
stdenv.mkDerivation {
  pname = "ka-clipd";
  version = "ka";

  src = ../../../suckless/.local/src/ka-clipd;

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    libx11
    libxfixes
  ];

  makeFlags = [
    "PREFIX=$(out)"
    "CC:=$(CC)"
  ];

  meta = {
    description = "Ka's X11 clipboard daemon";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "ka-clipd";
  };
}
