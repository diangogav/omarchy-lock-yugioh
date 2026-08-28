import QtQuick
import QtQuick.Effects
import qs.Commons
import qs.Ui

import "lib/Attributes.js" as Attributes

Item {
  id: root

  // --- Contract with Service.qml. Renaming or dropping any of these breaks
  // --- the fork against upstream; add new state below them instead.
  property string backgroundPath: ""
  property int backgroundVersion: 0
  property bool fingerprintConfigured: false
  property bool authenticatingPassword: false
  property string failureMessage: ""
  property int failedAttempts: 0
  property bool inputEnabled: true
  property bool loadBackground: true
  property string passwordText: ""

  signal submitPassword(string password)
  signal passwordTextEdited(string password)
  signal clearFailureRequested()
  signal wakeRequested()
  // --- End upstream contract.

  property var card: null
  property string cardError: ""
  property real batteryPercent: 100
  property bool batteryCharging: false
  property bool batteryPresent: false
  property bool syncingPasswordText: false

  readonly property var theme: Attributes.attributeTheme(card ? card.attribute : null)
  readonly property bool hasCard: card !== null

  readonly property int cardWidth: 300
  readonly property int cardHeight: Math.round(cardWidth * 1.458) // real card aspect
  readonly property int fieldWidth: 340
  readonly property int textWidth: 420
  readonly property int fieldHeight: 58
  readonly property bool errorState: failureMessage.length > 0

  function fileUrl(path) {
    if (!path) return ""
    return "file://" + String(path).split("/").map(encodeURIComponent).join("/")
  }

  function backgroundUrl(path) {
    if (!path) return ""
    return fileUrl(path) + "?v=" + backgroundVersion
  }

  function forcePasswordFocus() { passwordInput.forceActiveFocus() }

  function syncPasswordText() {
    if (passwordInput.text === passwordText) return
    syncingPasswordText = true
    passwordInput.text = passwordText
    syncingPasswordText = false
  }

  onPasswordTextChanged: syncPasswordText()
  onInputEnabledChanged: if (inputEnabled) Qt.callLater(forcePasswordFocus)
  Component.onCompleted: {
    syncPasswordText()
    if (inputEnabled) Qt.callLater(forcePasswordFocus)
  }

  Rectangle {
    anchors.fill: parent
    color: Color.background

    Image {
      id: wallpaper
      anchors.fill: parent
      source: root.loadBackground ? root.backgroundUrl(root.backgroundPath) : ""
      fillMode: Image.PreserveAspectCrop
      asynchronous: true
      cache: false
      sourceSize.width: width
      sourceSize.height: height
    }

    MultiEffect {
      anchors.fill: wallpaper
      source: wallpaper
      autoPaddingEnabled: false
      blurEnabled: root.loadBackground && wallpaper.status === Image.Ready
      blur: 1.0
      blurMax: 128
      blurMultiplier: 1.4
      contrast: -0.15
      brightness: -0.15
    }

    // Attribute light, radiating from the card. Replaced a flat full-screen
    // wash, which tinted every pixel equally and so read as a colour filter
    // rather than as the card lighting the room.
    Aura {
      anchors.fill: parent
      tint: root.theme.glow
      active: root.hasCard && (root.loadBackground || root.inputEnabled)
      intensity: root.hasCard ? 1 : 0

      Behavior on intensity { NumberAnimation { duration: 600 } }
      Behavior on tint { ColorAnimation { duration: 600 } }
    }

    // Drawn after the Aura on purpose. The vignette bottoms out near 72% black
    // at the screen edges — precisely where these rise from — so underneath it
    // the shafts were being erased by the very layer meant to frame them.
    Beams {
      anchors.fill: parent
      tint: root.theme.accent
      active: root.hasCard && (root.loadBackground || root.inputEnabled)
      intensity: root.hasCard ? 1 : 0
      Behavior on intensity { NumberAnimation { duration: 600 } }
    }

    Ambient {
      anchors.fill: parent
      effect: root.theme.effect
      tint: root.theme.accent
      density: 95
      active: root.hasCard && (root.loadBackground || root.inputEnabled)
    }

    MouseArea {
      anchors.fill: parent
      hoverEnabled: true
      onClicked: { root.wakeRequested(); root.forcePasswordFocus() }
      onPositionChanged: root.wakeRequested()
    }

    Column {
      anchors.centerIn: parent
      spacing: 26

      // ---- Card artwork -----------------------------------------------
      HoloCard {
        width: root.cardWidth
        height: root.cardHeight
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.hasCard

        artSource: root.hasCard ? root.fileUrl(root.card.imageLocal) : ""
        cardName: root.hasCard ? root.card.name : ""
        accent: root.theme.accent

        // The idle drift and hover tracking cost frames, so they stop once the
        // surface is neither shown nor accepting input.
        interactive: root.loadBackground || root.inputEnabled

        // The card sits above the view's wake MouseArea, so without this the
        // display would blank while the user was moving the pointer over it.
        onPointerMoved: root.wakeRequested()

        // Redrawn on every lock, so the card announces itself.
        NumberAnimation on scale {
          from: 0.94; to: 1.0; duration: 450; easing.type: Easing.OutBack
        }
      }

      // ---- Empty cache state -------------------------------------------
      // Stands in for the card, never for the password field: a lock screen
      // that hides the way in because its decoration failed to load is a lock
      // screen that has locked the user out of their own machine.
      Item {
        width: root.cardWidth
        height: root.cardHeight
        anchors.horizontalCenter: parent.horizontalCenter
        visible: !root.hasCard

        Rectangle {
          anchors.fill: parent
          radius: 10
          color: Qt.rgba(0, 0, 0, 0.45)
          border.width: 2
          border.color: "#3f3f46"

          Column {
            anchors.centerIn: parent
            width: parent.width - 40
            spacing: 12

            Text {
              width: parent.width
              text: "No cards cached"
              color: "#f5f5f7"
              font.family: Style.font.family
              font.pixelSize: 20
              font.bold: true
              horizontalAlignment: Text.AlignHCenter
            }

            Text {
              width: parent.width
              text: root.cardError.length > 0
                ? root.cardError
                : "Run ygo-lock-fetch to populate the card cache"
              color: "#8b8b95"
              font.family: Style.font.family
              font.pixelSize: 14
              horizontalAlignment: Text.AlignHCenter
              wrapMode: Text.WordWrap
            }
          }
        }
      }

      // ---- Card identity ----------------------------------------------
      Column {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 6
        visible: root.hasCard

        Text {
          anchors.horizontalCenter: parent.horizontalCenter
          text: root.hasCard ? root.card.name : ""
          color: "#f5f5f7"
          font.family: Style.font.family
          font.pixelSize: 22
          font.bold: true
        }

        Text {
          anchors.horizontalCenter: parent.horizontalCenter
          color: root.theme.accent
          font.family: Style.font.family
          font.pixelSize: 14
          font.letterSpacing: 1.5
          text: {
            if (!root.hasCard) return ""
            var bits = [root.card.attribute]
            if (root.card.pips) bits.push(root.card.pips.label + " " + root.card.pips.value)
            if (root.card.race) bits.push(root.card.race)
            return bits.join("  ·  ")
          }
        }

        // Spells and Traps have no combat stats, so the row disappears
        // entirely rather than printing a pair of dashes.
        Text {
          anchors.horizontalCenter: parent.horizontalCenter
          visible: root.hasCard && root.card.atk !== null
          color: "#d4d4d8"
          font.family: Style.font.family
          font.pixelSize: 15
          font.letterSpacing: 1
          text: {
            if (!root.hasCard || root.card.atk === null) return ""
            var atk = "ATK " + root.card.atk
            return root.card.def === null ? atk : atk + "   /   DEF " + root.card.def
          }
        }
      }

      // ---- Card text ---------------------------------------------------
      // The real card's text box. Normal Monsters carry flavour text, which is
      // printed in italics on the physical card, so the frame decides the style.
      Rectangle {
        width: root.textWidth
        anchors.horizontalCenter: parent.horizontalCenter
        implicitHeight: cardText.implicitHeight + 24
        visible: root.hasCard && cardText.text.length > 0
        radius: 6
        color: Qt.rgba(0, 0, 0, 0.45)
        border.width: 1
        border.color: Qt.rgba(root.theme.accent.r, root.theme.accent.g, root.theme.accent.b, 0.45)

        Text {
          id: cardText
          anchors.fill: parent
          anchors.margins: 12
          text: root.hasCard ? root.card.desc : ""
          color: "#d4d4d8"
          font.family: Style.font.family
          font.pixelSize: 13
          font.italic: root.hasCard && root.card.frame === "normal"
          lineHeight: 1.25
          wrapMode: Text.WordWrap
          horizontalAlignment: Text.AlignLeft

          // Some effect text runs long enough to push the password field off a
          // short screen, so it is capped and elided rather than allowed to grow.
          maximumLineCount: 6
          elide: Text.ElideRight
        }
      }

      // ---- Password ----------------------------------------------------
      Rectangle {
        id: inputField
        width: root.fieldWidth
        height: root.fieldHeight
        anchors.horizontalCenter: parent.horizontalCenter
        radius: Style.cornerRadius
        color: Qt.rgba(0, 0, 0, 0.55)
        border.width: 2
        border.color: root.errorState ? "#ef4444" : root.theme.accent
        clip: true

        Behavior on border.color { ColorAnimation { duration: 250 } }

        TextInput {
          id: passwordInput
          anchors.fill: parent
          anchors.leftMargin: 18 + (root.fingerprintConfigured ? 26 : 0)
          anchors.rightMargin: 18 + (root.fingerprintConfigured ? 26 : 0)
          verticalAlignment: TextInput.AlignVCenter
          horizontalAlignment: TextInput.AlignHCenter
          activeFocusOnPress: true
          clip: true
          enabled: root.inputEnabled && !root.authenticatingPassword
          readOnly: root.authenticatingPassword
          echoMode: TextInput.Password
          passwordCharacter: "●"
          passwordMaskDelay: 0
          color: "#f5f5f7"
          font.family: Style.font.family
          font.pixelSize: 20
          cursorVisible: activeFocus && root.inputEnabled && !root.authenticatingPassword && text.length > 0

          onTextChanged: {
            if (!root.syncingPasswordText) root.passwordTextEdited(text)
            if (text.length > 0) {
              root.wakeRequested()
              if (root.failureMessage.length > 0) root.clearFailureRequested()
            }
          }

          onAccepted: {
            var submitted = root.passwordText
            root.passwordTextEdited("")
            if (submitted.length > 0) root.submitPassword(submitted)
          }

          Keys.onPressed: function(event) {
            root.wakeRequested()
            if (event.key === Qt.Key_Escape || (event.modifiers & Qt.ControlModifier && event.key === Qt.Key_U)) {
              root.passwordTextEdited("")
              event.accepted = true
            }
          }
        }

        Text {
          anchors.fill: passwordInput
          visible: passwordInput.text.length === 0
          text: root.authenticatingPassword
            ? "Resolving…"
            : (root.errorState ? root.failureMessage : "Declare your password")
          color: root.authenticatingPassword ? "#f5f5f7" : (root.errorState ? "#ef4444" : "#8b8b95")
          font.family: Style.font.family
          font.pixelSize: 17
          font.italic: !root.authenticatingPassword && root.errorState
          horizontalAlignment: Text.AlignHCenter
          verticalAlignment: Text.AlignVCenter
          elide: Text.ElideRight
        }

        Text {
          anchors.right: parent.right
          anchors.rightMargin: 16
          anchors.verticalCenter: parent.verticalCenter
          visible: root.fingerprintConfigured
          text: "󰈷"
          color: "#8b8b95"
          font.family: Style.font.family
          font.pixelSize: 19
        }
      }

      // ---- Life points ---------------------------------------------------
      // Hidden entirely on a machine with no battery, where a permanently full
      // counter would be decoration pretending to be information.
      LpCounter {
        anchors.horizontalCenter: parent.horizontalCenter
        visible: root.batteryPresent
        batteryPercent: root.batteryPercent
        charging: root.batteryCharging
        accent: root.theme.accent
      }
    }

  }
}
