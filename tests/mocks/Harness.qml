// Headless smoke harness: stands in for the SDDM greeter environment so the real
// theme components can be instantiated outside SDDM. It provides the globals SDDM
// injects (config, sddm, userModel, sessionModel, keyboard, textConstants,
// virtualKeyboard) as properties/ids on the root object; QML resolves the
// components' unqualified references against them.
//
// Run headless via ../smoke.sh. The process exits 0 only if every component below
// constructs; a missing type, bad import, or invalid assignment aborts with a
// nonzero exit before onCompleted runs.
import QtQuick 2.15
import QtQuick.Controls 2.15

import "../../theme/Components"
import "../../theme/Components/palette.js" as Palette
import "mockconfig.js" as MockConfig

Pane {
    id: root

    width: 1920
    height: 1080
    font.pointSize: 13
    palette.buttonText: "#EB6D8A"
    palette.window: "#24152A"
    palette.highlight: "#F7456B"

    // --- injected globals (mocks) ---
    // config must be a plain JS object: its keys are uppercase-initial, which a
    // QML-declared property name cannot be (SDDM's real config is a C++ object).
    property var config: MockConfig.values
    property var colors: Palette.fromConfig(config)

    property QtObject sddm: QtObject {
        signal loginSucceeded()
        signal loginFailed()
        property bool canPowerOff: true
        property bool canReboot: true
        property bool canSuspend: true
        property bool canHibernate: true
        function login(user, pass, session) {}
        function powerOff() {}
        function reboot() {}
        function suspend() {}
        function hibernate() {}
    }

    property ListModel userModel: ListModel {
        property int lastIndex: 0
        ListElement { name: "testuser" }
    }

    property ListModel sessionModel: ListModel {
        property int lastIndex: 0
        ListElement { name: "plasma" }
    }

    property QtObject keyboard: QtObject {
        property bool capsLock: false
        property bool numLock: false
    }

    property QtObject textConstants: QtObject {
        property string loginFailed: "Login failed"
        property string capslockWarning: "Caps Lock is on"
        property string login: "Login"
        property string userName: "Username"
        property string password: "Password"
        property string shutdown: "Shutdown"
        property string reboot: "Restart"
        property string suspend: "Suspend"
        property string hibernate: "Hibernate"
    }

    // Stands in for Main.qml's VirtualKeyboard Loader.
    property QtObject virtualKeyboard: QtObject {
        property int status: Loader.Ready
        property var item: null
        property bool keyboardActive: false
        function switchState() {}
    }

    // --- components under test ---
    // LoginForm transitively instantiates RomanClock, Input, SystemButtons,
    // SessionButton and VirtualKeyboardButton, so it is the main aggregate smoke.
    LoginForm { visible: false }

    // Also exercised directly (RomanClock is the custom component; VirtualKeyboard
    // pulls in the QtQuick.VirtualKeyboard module).
    RomanClock { visible: false; width: 200 }
    VirtualKeyboard { visible: false }

    Component.onCompleted: Qt.exit(0)
}
