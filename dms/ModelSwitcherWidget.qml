pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root

    layerNamespacePlugin: "model-switcher"
    popoutWidth: 400
    popoutHeight: 0

    readonly property int pollInterval: {
        const configured = parseInt(pluginData.pollInterval === undefined ? 2 : pluginData.pollInterval);
        return isNaN(configured) ? 2 : Math.max(1, Math.min(30, configured));
    }
    readonly property bool showText: pluginData.showText === undefined ? true : pluginData.showText === true || pluginData.showText === "true"
    readonly property bool notifications: pluginData.notifications === undefined ? true : pluginData.notifications === true || pluginData.notifications === "true"

    readonly property color stateColor: {
        switch (controller.visualState) {
        case "qwen4": return Theme.primary;
        case "swift": return Theme.success;
        case "off": return Theme.surfaceVariantText;
        case "error": return Theme.error;
        case "busy": return Theme.info;
        default: return Theme.surfaceVariantText;
        }
    }

    ModelSwitcherController {
        id: controller
        pollInterval: root.pollInterval
        notificationsEnabled: root.notifications
    }

    Connections {
        target: controller
        function onNotificationRequested(title, body, isError) {
            if (isError)
                ToastService.showError(title, body);
            else
                ToastService.showInfo(title, body);
        }
    }

    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingXS

            DankIcon {
                anchors.verticalCenter: parent.verticalCenter
                name: controller.iconName
                size: root.iconSize
                color: root.stateColor
            }
            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                visible: root.showText
                text: controller.compactLabel
                color: root.stateColor
                font.pixelSize: Theme.fontSizeSmall
                font.weight: Theme.fontWeightMedium
            }
        }
    }

    verticalBarPill: Component {
        Column {
            spacing: Theme.spacingXS

            DankIcon {
                anchors.horizontalCenter: parent.horizontalCenter
                name: controller.iconName
                size: root.iconSize
                color: root.stateColor
            }
            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.showText
                text: controller.modelState === "off" ? "OFF" : controller.busy ? "…" : controller.compactLabel
                color: root.stateColor
                font.pixelSize: Theme.fontSizeSmall
                font.weight: Theme.fontWeightMedium
            }
        }
    }

    popoutContent: Component {
        ModelSwitcherPopup {
            controller: controller
            pluginRoot: root
        }
    }
}
