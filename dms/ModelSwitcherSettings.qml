import QtQuick
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

PluginSettings {
    id: root
    pluginId: "modelSwitcher"

    StyledText {
        width: parent.width
        text: "Local Model Switcher"
        color: Theme.surfaceText
        font.pixelSize: Theme.fontSizeLarge
        font.weight: Theme.fontWeightMedium
    }

    StyledText {
        width: parent.width
        text: "Switch between Qwen4 and Swift 1.5, or stop both services to release GPU and RAM."
        color: Theme.surfaceVariantText
        font.pixelSize: Theme.fontSizeSmall
        wrapMode: Text.WordWrap
    }

    SliderSetting {
        settingKey: "pollInterval"
        label: "Status polling interval"
        description: "How often the bar checks service and API readiness."
        defaultValue: 2
        minimum: 1
        maximum: 30
        unit: " s"
        startIcon: "schedule"
    }

    ToggleSetting {
        settingKey: "showText"
        label: "Show model name"
        description: "Show the active model or off state in the bar."
        defaultValue: true
    }

    ToggleSetting {
        settingKey: "notifications"
        label: "Action notifications"
        description: "Show DMS toasts when model switches complete or fail."
        defaultValue: true
    }
}
