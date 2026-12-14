{
  writeShellApplication,
  ffmpeg,
  slop,
  xdotool,
  rofi,
  dmenu,
  pulseaudio,
  libnotify,
  xclip,
  coreutils,
  procps,
  gawk,
}:
writeShellApplication {
  name = "record";
  runtimeInputs = [
    ffmpeg
    slop
    xdotool
    rofi
    dmenu
    pulseaudio
    libnotify
    xclip
    coreutils
    procps
    gawk
  ];
  excludeShellChecks = [ "SC2174" ];
  text = builtins.readFile ../../../scripts/.local/bin/record;
}
