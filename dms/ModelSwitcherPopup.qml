import QtQuick
import QtQuick.Layouts
import qs.Common
import qs.Widgets
import qs.Modules.Plugins

PopoutComponent {
    id: root

    property var controller: null
    property var pluginRoot: null

    headerText: ""
    detailsText: ""
    focus: true

    Component.onCompleted: forceActiveFocus()

    ColumnLayout {
        width: root.width
        spacing: Theme.spacingM

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingM

            StyledRect {
                Layout.preferredWidth: 48
                Layout.preferredHeight: 48
                radius: Theme.cornerRadiusS
                color: Theme.primaryBackground

                DankIcon {
                    anchors.centerIn: parent
                    name: controller.iconName
                    size: Theme.iconSizeLarge
                    color: pluginRoot.stateColor
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.spacingXS

                StyledText {
                    text: "Local inference"
                    color: Theme.surfaceText
                    font.pixelSize: Theme.fontSizeLarge
                    font.weight: Theme.fontWeightBold
                }
                StyledText {
                    Layout.fillWidth: true
                    text: controller.detail
                    color: pluginRoot.stateColor
                    font.pixelSize: Theme.fontSizeSmall
                    wrapMode: Text.WordWrap
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.spacingM

            DankButton {
                Layout.fillWidth: true
                text: "Qwen4"
                iconName: "memory"
                minimumWidth: 0
                enabled: controller.ableToRun && !(controller.modelState === "qwen4" && controller.ready)
                busy: controller.pendingAction === "qwen4"
                onClicked: controller.selectModel("qwen4")
            }
            DankButton {
                Layout.fillWidth: true
                text: "Swift 1.5"
                iconName: "memory"
                minimumWidth: 0
                enabled: controller.ableToRun && !(controller.modelState === "swift" && controller.ready)
                busy: controller.pendingAction === "swift"
                onClicked: controller.selectModel("swift")
            }
        }

        DankButton {
            Layout.fillWidth: true
            text: "Off · release GPU and RAM"
            iconName: "power_settings_new"
            minimumWidth: 0
            enabled: controller.ableToRun && controller.modelState !== "off"
            busy: controller.pendingAction === "off"
            backgroundColor: Theme.warning
            textColor: Theme.background
            onClicked: controller.selectModel("off")
        }

        StyledText {
            Layout.fillWidth: true
            text: "Only one model service can be active. Switching models stops the other service first. Off unloads both."
            color: Theme.surfaceVariantText
            font.pixelSize: Theme.fontSizeSmall
            wrapMode: Text.WordWrap
        }

        StyledText {
            Layout.fillWidth: true
            visible: controller.message.length > 0
            text: controller.message
            color: Theme.error
            font.pixelSize: Theme.fontSizeSmall
            wrapMode: Text.WordWrap
        }
    }
}
