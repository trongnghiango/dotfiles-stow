{
  writeShellApplication,
  coreutils,
  gawk,
  xrandr,
  brightnessctl,
  libnotify,
}:
writeShellApplication {
  name = "ka-night";
  runtimeInputs = [
    coreutils
    gawk
    xrandr
    brightnessctl
    libnotify
  ];
  excludeShellChecks = [ "SC2174" ];
  text = builtins.readFile ../../../scripts/.local/bin/ka-night;
}
