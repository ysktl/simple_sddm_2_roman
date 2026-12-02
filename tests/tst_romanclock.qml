// Component test for Components/RomanClock.qml, instantiated under a mock SDDM
// context (a `root` object providing font + `config`). Verifies it builds and,
// as a regression for the "invisible black clock" bug, that its colors resolve
// from config instead of hardcoded black.
// Run: /usr/lib/qt6/bin/qmltestrunner -input tests/tst_romanclock.qml
import QtQuick 2.15
import QtQuick.Controls 2.15
import QtTest 1.15

import "../Components"
import "mocks/mockconfig.js" as MockConfig

// File root doubles as the components' `root`: RomanClock reads root.font and
// the unqualified `config`, both of which resolve to this object.
Pane {
    id: root
    font.pointSize: 13
    property var config: MockConfig.values

    RomanClock {
        id: clock
        width: 240
    }

    TestCase {
        name: "RomanClock"
        when: windowShown

        function test_builds() {
            verify(clock !== null)
            compare(clock.romanNumerals.length, 12)
            compare(clock.romanNumerals[0], "XII")
        }

        function test_timeInRange() {
            // Component.onCompleted ran updateTime(); values must be valid clock parts.
            verify(clock.currentHour >= 0 && clock.currentHour <= 11)
            verify(clock.currentMinute >= 0 && clock.currentMinute <= 59)
            verify(clock.currentSeconds >= 0 && clock.currentSeconds <= 59)
        }

        function test_colorsFromConfig() {
            // Regression: colors must come from config, not be hardcoded black.
            compare(String(clock.clockColor), MockConfig.values.TimeTextColor.toLowerCase())
            compare(String(clock.secondsColor), MockConfig.values.HighlightBackgroundColor.toLowerCase())
            verify(String(clock.clockColor) !== "#000000")
        }

        function test_secondsColorFallback() {
            // When HighlightBackgroundColor is empty, seconds hand falls back to red.
            var saved = root.config.HighlightBackgroundColor
            root.config.HighlightBackgroundColor = ""
            var probe = Qt.createQmlObject(
                'import QtQuick; import "../Components"; RomanClock { width: 100 }',
                root, "probe.qml")
            compare(String(probe.secondsColor), "#ff0000")
            probe.destroy()
            root.config.HighlightBackgroundColor = saved
        }
    }
}
