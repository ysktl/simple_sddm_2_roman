// Config created by Keyitdev https://github.com/Keyitdev/sddm-astronaut-theme
// Distributed under the GPLv3+ License https://www.gnu.org/licenses/gpl-3.0.html
//
// Pure clock math for RomanClock.qml. No QML/SDDM globals are referenced here,
// so this module is unit-testable in isolation (see tests/tst_clocklogic.qml).
.pragma library

// Clock-face labels, starting at the 12 o'clock position and going clockwise.
var romanNumerals = ["XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"];

// Hour-hand angle in degrees (0 = pointing up / XII), advancing with the minutes.
function hourHandRotation(hour, minute) {
    return ((hour % 12) * 30) + (minute * 0.5);
}

// Minute-hand angle in degrees (0 = up).
function minuteHandRotation(minute) {
    return minute * 6;
}

// Seconds-hand angle in degrees (0 = up).
function secondsHandRotation(seconds) {
    return seconds * 6;
}

// Angle (radians) of a numeral slot, 0..11, measured from the positive x-axis.
// index 0 (XII) is at -90deg = straight up.
function numeralAngleRad(index) {
    return (index * 30 - 90) * Math.PI / 180;
}

// Top-left (x, y) for centering a numeral label of the given size on the face.
// faceWidth/faceHeight are the clock-face dimensions; inset is the distance the
// numerals sit in from the edge; labelWidth/labelHeight center the label on the point.
function numeralPos(index, faceWidth, faceHeight, inset, labelWidth, labelHeight) {
    var angle = numeralAngleRad(index);
    var radius = faceWidth / 2 - inset;
    return {
        x: faceWidth / 2 + radius * Math.cos(angle) - labelWidth / 2,
        y: faceHeight / 2 + radius * Math.sin(angle) - labelHeight / 2
    };
}
