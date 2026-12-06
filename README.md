# DMS Model Switcher

A DankMaterialShell/Quickshell widget for switching between Qwen4 and Swift 1.5,
or stopping both to release their GPU and RAM allocations.

The widget follows the same structure as the XM headset plugin:

- `dms/ModelSwitcherWidget.qml`: bar presentation.
- `dms/ModelSwitcherController.qml`: service/API polling and single-flight
  actions.
- `dms/ModelSwitcherPopup.qml`: Qwen4, Swift, and Off controls.
- `dms/ModelSwitcherSettings.qml`: polling and notification settings.
- `model-switch.sh`: model service transition backend.

## Flake outputs

For each supported system:

- `model-switch`: the service-switching command.
- `dms-plugin`: the DMS plugin directory.
- `default`: aliases `model-switch`.

## Installation

Add the input:

```nix
inputs.dms-model-switcher.url = "github:LukeTandjung/dms-model-switcher";
```

Expose the backend and register the plugin:

```nix
environment.systemPackages = [
  inputs.dms-model-switcher.packages.${pkgs.system}.model-switch
];

xdg.config.files = {
  "DankMaterialShell/plugins/modelSwitcher".source =
    inputs.dms-model-switcher.packages.${pkgs.system}.dms-plugin;
};
```

Add this to the desired bar's widget list:

```nix
{
  id = "modelSwitcher";
  enabled = true;
}
```

Enable it during DMS activation:

```bash
dms ipc call plugins enable modelSwitcher
```

## Service contract

The backend expects these NixOS systemd services:

- `basalt-qwen4.service`
- `ninfer.service`

Both should be manual-only (`wantedBy = [ ]`) so Off persists across reboots.
The backend stops the other model before starting the selected one and uses
`/run/wrappers/bin/sudo -n` for non-root NixOS users.

## CLI

```bash
model-switch qwen4
model-switch swift
model-switch off
model-switch status
```

The status command returns JSON containing `state`, `ready`, and `detail`. Qwen4
readiness requires the Basalt API to report the model as loaded; Swift readiness
requires its model to appear in the API model list.
