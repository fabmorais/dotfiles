import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Effects

Item {
    id: root

    width: 1920
    height: 1080

    // ── Palette from theme.conf ────────────────────────────────────────
    readonly property color cBackground: config.colorBackground || "#131317"
    readonly property color cSurface:    config.colorSurface    || "#201f23"
    readonly property color cSurfaceHi:  config.colorSurfaceHigh || "#2a292e"
    readonly property color cText:       config.colorText       || "#e5e1e7"
    readonly property color cSubtext:    config.colorSubtext    || "#c8c5d1"
    readonly property color cPrimary:    config.colorPrimary    || "#c2c1ff"
    readonly property color cOnPrimary:  config.colorOnPrimary  || "#2a2a60"
    readonly property color cOutline:    config.colorOutline    || "#918f9a"
    readonly property color cError:      config.colorError      || "#ffb4ab"
    readonly property string fontFamily: config.fontFamily || "Rubik"

    property string currentUser: userModel.lastUser
    property int    sessionIndex: sessionModel.lastIndex

    // live clock
    property var now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    Connections {
        target: sddm
        function onLoginSucceeded() { errorLabel.text = "" }
        function onLoginFailed() {
            errorLabel.text = "Senha incorreta"
            password.selectAll()
            password.forceActiveFocus()
            shake.restart()
        }
    }

    // ── Background + blur ──────────────────────────────────────────────
    Image {
        id: bg
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
        visible: false
        asynchronous: true
        cache: true
    }
    MultiEffect {
        source: bg
        anchors.fill: parent
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1.0
        blurMax: Number(config.blurMax) || 64
        brightness: -(Number(config.backgroundDim) || 0.45)
    }
    Rectangle {
        anchors.fill: parent
        color: root.cBackground
        opacity: 0.25
    }

    // ── Clock (top centre) ─────────────────────────────────────────────
    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.13
        spacing: 2

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDateTime(root.now, config.hourFormat || "HH:mm")
            color: root.cText
            font.family: root.fontFamily
            font.pixelSize: 92
            font.weight: Font.Medium
        }
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDateTime(root.now, config.dateFormat || "dddd, d MMMM")
            color: root.cSubtext
            font.family: root.fontFamily
            font.pixelSize: 20
        }
    }

    // ── Login card (centre) ────────────────────────────────────────────
    Rectangle {
        id: card
        width: 360
        height: contentCol.implicitHeight + 56
        radius: 28
        color: root.cSurface
        opacity: 0.92
        anchors.centerIn: parent
        border.width: 1
        border.color: Qt.rgba(root.cOutline.r, root.cOutline.g, root.cOutline.b, 0.18)

        // subtle shake on failed login
        SequentialAnimation {
            id: shake
            loops: 1
            NumberAnimation { target: card; property: "anchors.horizontalCenterOffset"; to: 12; duration: 50 }
            NumberAnimation { target: card; property: "anchors.horizontalCenterOffset"; to: -12; duration: 50 }
            NumberAnimation { target: card; property: "anchors.horizontalCenterOffset"; to: 0; duration: 50 }
        }

        ColumnLayout {
            id: contentCol
            anchors.centerIn: parent
            width: parent.width - 56
            spacing: 16

            // avatar
            Item {
                Layout.alignment: Qt.AlignHCenter
                width: 92; height: 92

                Rectangle {
                    id: avatarMask
                    anchors.fill: parent
                    radius: width / 2
                    color: "white"
                    layer.enabled: true
                    visible: false
                }
                Image {
                    id: avatarImg
                    anchors.fill: parent
                    source: config.avatar
                    fillMode: Image.PreserveAspectCrop
                    visible: false
                    asynchronous: true
                }
                MultiEffect {
                    source: avatarImg
                    anchors.fill: parent
                    maskEnabled: true
                    maskSource: avatarMask
                }
                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: "transparent"
                    border.width: 2
                    border.color: root.cPrimary
                }
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                text: root.currentUser
                color: root.cText
                font.family: root.fontFamily
                font.pixelSize: 22
                font.weight: Font.Medium
            }

            // password field + submit
            Rectangle {
                Layout.fillWidth: true
                height: 48
                radius: 14
                color: root.cSurfaceHi
                border.width: password.activeFocus ? 2 : 1
                border.color: password.activeFocus ? root.cPrimary
                              : Qt.rgba(root.cOutline.r, root.cOutline.g, root.cOutline.b, 0.25)

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 6
                    spacing: 8

                    TextField {
                        id: password
                        Layout.fillWidth: true
                        echoMode: TextInput.Password
                        passwordCharacter: "●"
                        placeholderText: "Senha"
                        placeholderTextColor: Qt.rgba(root.cSubtext.r, root.cSubtext.g, root.cSubtext.b, 0.5)
                        color: root.cText
                        font.family: root.fontFamily
                        font.pixelSize: 16
                        background: null
                        focus: true
                        onTextChanged: errorLabel.text = ""
                        onAccepted: sddm.login(root.currentUser, password.text, root.sessionIndex)
                        Component.onCompleted: forceActiveFocus()
                    }

                    // submit arrow
                    Rectangle {
                        width: 38; height: 38; radius: 12
                        color: submitArea.containsMouse ? root.cPrimary
                               : Qt.rgba(root.cPrimary.r, root.cPrimary.g, root.cPrimary.b, 0.85)
                        Text {
                            anchors.centerIn: parent
                            text: "arrow_forward"
                            font.family: "Material Symbols Rounded"
                            font.pixelSize: 22
                            color: root.cOnPrimary
                        }
                        MouseArea {
                            id: submitArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: sddm.login(root.currentUser, password.text, root.sessionIndex)
                        }
                    }
                }
            }

            Text {
                id: errorLabel
                Layout.alignment: Qt.AlignHCenter
                text: ""
                color: root.cError
                font.family: root.fontFamily
                font.pixelSize: 13
                visible: text.length > 0
            }
        }
    }

    // ── Footer: session selector (left) + power (right) ────────────────
    RowLayout {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 28
        anchors.bottomMargin: 24
        spacing: 10

        Text {
            text: "desktop_windows"
            font.family: "Material Symbols Rounded"
            font.pixelSize: 20
            color: root.cSubtext
        }
        ComboBox {
            id: sessionBox
            model: sessionModel
            textRole: "name"
            currentIndex: sessionModel.lastIndex
            onActivated: root.sessionIndex = currentIndex
            font.family: root.fontFamily
            font.pixelSize: 14
            Layout.preferredWidth: 200

            contentItem: Text {
                leftPadding: 10
                text: sessionBox.displayText
                color: root.cText
                font: sessionBox.font
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                radius: 12
                color: Qt.rgba(root.cSurface.r, root.cSurface.g, root.cSurface.b, 0.85)
                border.width: 1
                border.color: Qt.rgba(root.cOutline.r, root.cOutline.g, root.cOutline.b, 0.2)
            }
        }
    }

    RowLayout {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 28
        anchors.bottomMargin: 24
        spacing: 12

        component PowerButton: Rectangle {
            property string glyph
            property bool enabled: true
            signal triggered()
            width: 44; height: 44; radius: 14
            color: pbArea.containsMouse ? root.cSurfaceHi
                   : Qt.rgba(root.cSurface.r, root.cSurface.g, root.cSurface.b, 0.85)
            opacity: enabled ? 1 : 0.35
            Text {
                anchors.centerIn: parent
                text: parent.glyph
                font.family: "Material Symbols Rounded"
                font.pixelSize: 22
                color: root.cText
            }
            MouseArea {
                id: pbArea
                anchors.fill: parent
                hoverEnabled: true
                enabled: parent.enabled
                cursorShape: Qt.PointingHandCursor
                onClicked: parent.triggered()
            }
        }

        PowerButton {
            glyph: "bedtime"; enabled: sddm.canSuspend
            onTriggered: sddm.suspend()
        }
        PowerButton {
            glyph: "restart_alt"; enabled: sddm.canReboot
            onTriggered: sddm.reboot()
        }
        PowerButton {
            glyph: "power_settings_new"; enabled: sddm.canPowerOff
            onTriggered: sddm.powerOff()
        }
    }
}
