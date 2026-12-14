{
  lib,
  stdenv,
  pkg-config,
  libxcb,
  alsa-lib,
}:
stdenv.mkDerivation {
  pname = "dwmblocks";
  version = "ka";

  src = ../../../suckless/.local/src/dwmblocks;

  nativeBuildInputs = [ pkg-config ];
  buildInputs = [
    libxcb
    alsa-lib
  ];

  makeFlags = [ "CC:=$(CC)" ];

  installPhase = ''
    runHook preInstall
    make install PREFIX=$out
    runHook postInstall
  '';

  meta = {
    description = "Ka's dwmblocks build";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "dwmblocks";
  };
}
