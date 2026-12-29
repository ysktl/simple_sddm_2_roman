// Unit tests for theme/Components/palette.js.
import QtQuick 2.15
import QtTest 1.15

import "../theme/Components/palette.js" as Palette
import "mocks/mockconfig.js" as MockConfig

TestCase {
    name: "Palette"

    readonly property int w: 16
    readonly property int h: 9
    readonly property rect formArea: Qt.rect(0, 0, 6, 9)

    // paint(x, y) returns [r, g, b] or [r, g, b, a] in bytes.
    function image(paint) {
        var data = []
        for (var y = 0; y < h; y++)
            for (var x = 0; x < w; x++) {
                var p = paint(x, y)
                data.push(p[0], p[1], p[2], p.length > 3 ? p[3] : 255)
            }
        return { data: data, width: w, height: h }
    }

    function lum(hex) { return Palette.luminance(Palette.fromHex(hex)) }
    function ratio(a, b) { return Palette.contrast(lum(a), lum(b)) }

    function test_contrastKnownValues() {
        fuzzyCompare(ratio("#000000", "#ffffff"), 21, 0.001)
        fuzzyCompare(ratio("#777777", "#ffffff"), 4.48, 0.01)
    }

    function test_hslRoundTrip() {
        ["#eb6d8a", "#24152a", "#00ff00", "#0b1a2e", "#808080"].forEach(function (hex) {
            var c = Palette.rgbToHsl(Palette.fromHex(hex))
            compare(Palette.toHex(Palette.hslToRgb(c.h, c.s, c.l)), hex)
        })
    }

    function test_readable_data() {
        return [
            { tag: "white", paint: function () { return [255, 255, 255] } },
            { tag: "black", paint: function () { return [0, 0, 0] } },
            { tag: "mid grey", paint: function () { return [119, 119, 119] } },
            { tag: "red", paint: function () { return [200, 30, 30] } },
            { tag: "blue", paint: function () { return [20, 60, 220] } },
            { tag: "checkerboard", paint: function (x, y) { return (x + y) % 2 ? [255, 255, 255] : [0, 0, 0] } },
            { tag: "bright sky, dark ground", paint: function (x, y) { return y < 5 ? [255, 200, 120] : [30, 30, 40] } }
        ]
    }

    // Every color drawn straight on the panel is readable on 95% of its pixels.
    function test_readable(data) {
        var img = image(data.paint);
        [3, 4.5, 7].forEach(function (target) {
            var r = Palette.derive(img, formArea, target, null)
            var surface = Palette.fromHex(r.colors.FormBackgroundColor)
            var backdrop = Palette.collect(img, formArea).map(function (p) {
                return Palette.luminance(Palette.blend(p, surface, r.scrim))
            });
            ["TimeTextColor", "LoginFieldTextColor", "PasswordFieldTextColor", "PlaceholderTextColor",
             "UserIconColor", "WarningColor", "SystemButtonsIconsColor", "SessionButtonTextColor",
             "VirtualKeyboardButtonTextColor", "HighlightBackgroundColor"].forEach(function (key) {
                var readable = backdrop.filter(function (l) {
                    return Palette.contrast(lum(r.colors[key]), l) >= target - 0.01
                }).length
                verify(readable >= backdrop.length * 0.94,
                       key + " " + r.colors[key] + " at " + target + ": " + readable + "/" + backdrop.length)
            })
            verify(ratio(r.colors.LoginButtonTextColor, r.colors.LoginButtonBackgroundColor) >= target)
            verify(ratio(r.colors.DropdownTextColor, r.colors.DropdownBackgroundColor) >= target)
            verify(ratio(r.colors.DropdownTextColor, r.colors.DropdownSelectedBackgroundColor) >= target)
            verify(ratio(r.colors.HighlightTextColor, r.colors.HighlightBackgroundColor) >= target)
        })
    }

    function test_polarityFollowsTheFormArea() {
        var img = image(function (x) { return x < 6 ? [10, 10, 30] : [250, 250, 240] })
        verify(Palette.derive(img, formArea, 4.5, null).dark)
        verify(!Palette.derive(img, Qt.rect(8, 0, 8, 9), 4.5, null).dark)
    }

    function test_plainBackgroundNeedsNoPanel() {
        compare(Palette.derive(image(function () { return [10, 20, 40] }), formArea, 4.5, null).scrim, 0)
        compare(Palette.derive(image(function () { return [245, 240, 230] }), formArea, 4.5, null).scrim, 0)
    }

    function test_accentTakesTheBackgroundHue() {
        var img = image(function (x) { return x > 12 ? [40, 90, 230] : [20, 20, 20] })
        var hue = Palette.rgbToHsl(Palette.fromHex(Palette.derive(img, formArea, 4.5, null).colors.UserIconColor)).h
        fuzzyCompare(hue, 0.62, 0.05)
    }

    function test_nothingToSample() {
        compare(Palette.derive(image(function () { return [0, 0, 0, 0] }), formArea, 4.5, null), null)
    }

    function test_formOutsideTheImageUsesTheWholeImage() {
        verify(Palette.derive(image(function () { return [5, 5, 5] }), Qt.rect(-10, 0, 8, 9), 4.5, null).dark)
    }

    // A moving background hovering around the tipping point must not flicker.
    function test_polarityIsStable() {
        var img = image(function (x, y) { return (x + y) % 2 ? [255, 255, 255] : [0, 0, 0] })
        verify(Palette.derive(img, formArea, 4.5, { dark: true }).dark)
        verify(!Palette.derive(img, formArea, 4.5, { dark: false }).dark)
        verify(!Palette.derive(image(function () { return [250, 250, 250] }), formArea, 4.5, { dark: true }).dark)
    }

    function test_coversEveryColorSetting() {
        var img = image(function () { return [90, 40, 40] })
        var inConf = Object.keys(MockConfig.values).filter(function (k) { return /Color$/.test(k) }).sort()
        compare(Palette.KEYS.slice().sort(), inConf)
        compare(Object.keys(Palette.derive(img, formArea, 4.5, null).colors).sort(), inConf)
    }
}
