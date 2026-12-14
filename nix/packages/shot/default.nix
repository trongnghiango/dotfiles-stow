{
  writeShellApplication,
  maim,
  libnotify,
  xdotool,
  xclip,
  coreutils,
}:
writeShellApplication {
  name = "shot";
  runtimeInputs = [
    maim
    libnotify
    xdotool
    xclip
    coreutils
  ];
  bashOptions = [ ];
  text = builtins.readFile ../../../scripts/.local/bin/shot;
}
