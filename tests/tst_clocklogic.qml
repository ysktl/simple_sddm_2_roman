// Unit tests for Components/clocklogic.js — pure functions, no SDDM globals.
// Run: /usr/lib/qt6/bin/qmltestrunner -input tests/tst_clocklogic.qml
import QtQuick 2.15
import QtTest 1.15

import "../theme/Components/clocklogic.js" as CL

TestCase {
    name: "ClockLogic"

    function test_numerals() {
        compare(CL.romanNumerals.length, 12)
        compare(CL.romanNumerals[0], "XII")  // 12 o'clock slot
        compare(CL.romanNumerals[1], "I")
        compare(CL.romanNumerals[3], "III")  // 3 o'clock
        compare(CL.romanNumerals[6], "VI")   // 6 o'clock
        compare(CL.romanNumerals[11], "XI")
    }

    function test_hourHand_data() {
        return [
            { tag: "12:00 -> up",    h: 12, m: 0,  deg: 0 },
            { tag: "0:00 -> up",     h: 0,  m: 0,  deg: 0 },
            { tag: "3:00 -> right",  h: 3,  m: 0,  deg: 90 },
            { tag: "6:00 -> down",   h: 6,  m: 0,  deg: 180 },
            { tag: "9:00 -> left",   h: 9,  m: 0,  deg: 270 },
            // minutes nudge the hour hand: +0.5 deg per minute
            { tag: "3:30",           h: 3,  m: 30, deg: 105 },
            { tag: "wraps past 12",  h: 13, m: 0,  deg: 30 },
        ]
    }
    function test_hourHand(d) {
        compare(CL.hourHandRotation(d.h, d.m), d.deg)
    }

    function test_minuteHand() {
        compare(CL.minuteHandRotation(0), 0)
        compare(CL.minuteHandRotation(15), 90)
        compare(CL.minuteHandRotation(30), 180)
        compare(CL.minuteHandRotation(45), 270)
    }

    function test_secondsHand() {
        compare(CL.secondsHandRotation(0), 0)
        compare(CL.secondsHandRotation(30), 180)
        compare(CL.secondsHandRotation(45), 270)
    }

    function test_numeralAngle() {
        // index 0 (XII) points straight up = -90 degrees = -PI/2 radians
        fuzzyCompare(CL.numeralAngleRad(0), -Math.PI / 2, 1e-9)
        // index 3 (III) points right = 0 radians
        fuzzyCompare(CL.numeralAngleRad(3), 0, 1e-9)
        // index 6 (VI) points down = +PI/2 radians
        fuzzyCompare(CL.numeralAngleRad(6), Math.PI / 2, 1e-9)
    }

    function test_numeralPos() {
        var W = 200, inset = 40, lw = 20, lh = 20
        var center = W / 2            // 100
        var radius = W / 2 - inset    // 60
        // XII (index 0): top -> x at center, y above center
        var p0 = CL.numeralPos(0, W, W, inset, lw, lh)
        fuzzyCompare(p0.x, center - lw / 2, 1e-6)
        fuzzyCompare(p0.y, center - radius - lh / 2, 1e-6)
        // III (index 3): right -> x = center + radius, y at center
        var p3 = CL.numeralPos(3, W, W, inset, lw, lh)
        fuzzyCompare(p3.x, center + radius - lw / 2, 1e-6)
        fuzzyCompare(p3.y, center - lh / 2, 1e-6)
        // VI (index 6): bottom
        var p6 = CL.numeralPos(6, W, W, inset, lw, lh)
        fuzzyCompare(p6.x, center - lw / 2, 1e-6)
        fuzzyCompare(p6.y, center + radius - lh / 2, 1e-6)
    }
}
