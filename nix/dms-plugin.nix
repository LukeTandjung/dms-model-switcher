{ runCommand }:
runCommand "model-switcher-dms-plugin" { } ''
  cp --recursive ${../dms} $out
''
