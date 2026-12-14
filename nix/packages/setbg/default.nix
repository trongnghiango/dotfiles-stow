{
  writeShellApplication,
  file,
  imagemagick,
  libwebp,
  xwallpaper,
  libnotify,
  procps,
  coreutils,
  findutils,
}:
writeShellApplication {
  name = "setbg";
  runtimeInputs = [
    file
    imagemagick
    libwebp
    xwallpaper
    libnotify
    procps
    coreutils
    findutils
  ];
  excludeShellChecks = [
    "SC2034"
    "SC2220"
  ];
  text = builtins.readFile ../../../scripts/.local/bin/setbg;
}
