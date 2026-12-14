{
  writeShellApplication,
  xset,
  setxkbmap,
  xcape,
  xdotool,
  psmisc,
}:
writeShellApplication {
  name = "remaps";
  runtimeInputs = [
    xset
    setxkbmap
    xcape
    xdotool
    psmisc
  ];
  text = builtins.readFile ../../../scripts/.local/bin/remaps;
}
