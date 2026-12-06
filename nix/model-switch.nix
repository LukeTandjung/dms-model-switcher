{ writeShellApplication, curl, python3, systemd }:
writeShellApplication {
  name = "model-switch";
  runtimeInputs = [
    curl
    python3
    systemd
  ];
  text = builtins.readFile ../model-switch.sh;
}
