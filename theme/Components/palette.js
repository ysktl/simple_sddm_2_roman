// Derives the theme's colors from the pixels of the rendered background.
// Pure functions, no QML/SDDM globals (see tests/tst_palette.qml).
//
// All text in the form shares one polarity (light on dark or dark on light).
// `scrim` is the opacity of the surface-colored panel behind the form, raised
// only as far as the background needs for the text to stay readable.
.pragma library

var KEYS = [
    "TimeTextColor", "FormBackgroundColor", "BackgroundColor", "DimBackgroundColor",
    "LoginFieldBackgroundColor", "PasswordFieldBackgroundColor",
    "LoginFieldTextColor", "PasswordFieldTextColor", "UserIconColor", "PasswordIconColor",
    "PlaceholderTextColor", "WarningColor",
    "LoginButtonTextColor", "LoginButtonBackgroundColor", "SystemButtonsIconsColor",
    "SessionButtonTextColor", "VirtualKeyboardButtonTextColor",
    "DropdownTextColor", "DropdownSelectedBackgroundColor", "DropdownBackgroundColor",
    "HighlightTextColor", "HighlightBackgroundColor", "HighlightBorderColor",
    "HoverUserIconColor", "HoverPasswordIconColor", "HoverSystemButtonsIconsColor",
    "HoverSessionButtonTextColor", "HoverVirtualKeyboardButtonTextColor"
];

// Share of the form's pixels allowed to fall below the contrast target.
var OUTLIERS = 0.05;
// Extra contrast for body text, leaving room for the more saturated accent.
var HEADROOM = 1.25;
var MAX_SCRIM = 0.9;
// Scrim saving required before a moving background may flip the polarity.
var FLIP_MARGIN = 0.15;

function fromConfig(config) {
    var colors = {};
    KEYS.forEach(function (key) { colors[key] = config[key]; });
    return colors;
}

function luminance(rgb) {
    var c = rgb.map(function (v) {
        return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
    });
    return 0.2126 * c[0] + 0.7152 * c[1] + 0.0722 * c[2];
}

function contrast(lumA, lumB) {
    return (Math.max(lumA, lumB) + 0.05) / (Math.min(lumA, lumB) + 0.05);
}

function hslToRgb(h, s, l) {
    var a = s * Math.min(l, 1 - l);
    return [0, 8, 4].map(function (n) {
        var k = (n + h * 12) % 12;
        return l - a * Math.max(-1, Math.min(k - 3, 9 - k, 1));
    });
}

function rgbToHsl(rgb) {
    var max = Math.max.apply(null, rgb), min = Math.min.apply(null, rgb);
    var d = max - min, l = (max + min) / 2;
    if (d === 0)
        return { h: 0, s: 0, l: l };
    var h = max === rgb[0] ? (rgb[1] - rgb[2]) / d + 6
          : max === rgb[1] ? (rgb[2] - rgb[0]) / d + 2
          : (rgb[0] - rgb[1]) / d + 4;
    return { h: (h % 6) / 6, s: d / (1 - Math.abs(2 * l - 1)), l: l };
}

function toHex(rgb) {
    return "#" + rgb.map(function (v) {
        return ("0" + Math.round(v * 255).toString(16)).slice(-2);
    }).join("");
}

function fromHex(hex) {
    return [1, 3, 5].map(function (i) { return parseInt(hex.substr(i, 2), 16) / 255; });
}

function blend(under, over, alpha) {
    return under.map(function (v, i) { return v + (over[i] - v) * alpha; });
}

function percentile(values, p) {
    var sorted = values.slice().sort(function (a, b) { return a - b; });
    return sorted[Math.round((sorted.length - 1) * p)];
}

// Opaque pixels inside rect. Letterboxing and undecoded video are transparent.
function collect(image, rect) {
    var pixels = [];
    var x1 = Math.min(image.width, Math.ceil(rect.x + rect.width));
    var y1 = Math.min(image.height, Math.ceil(rect.y + rect.height));
    for (var y = Math.max(0, Math.floor(rect.y)); y < y1; y++) {
        for (var x = Math.max(0, Math.floor(rect.x)); x < x1; x++) {
            var i = 4 * (y * image.width + x);
            if (image.data[i + 3] > 127)
                pixels.push([image.data[i] / 255, image.data[i + 1] / 255, image.data[i + 2] / 255]);
        }
    }
    return pixels;
}

// Most prominent vivid hue, weighted by chroma so that large grey areas don't win.
function dominantHue(pixels) {
    var BINS = 24;
    var bins = [];
    for (var b = 0; b < BINS; b++)
        bins.push([0, 0, 0, 0]);
    pixels.forEach(function (p) {
        var chroma = Math.max.apply(null, p) - Math.min.apply(null, p);
        var bin = bins[Math.floor(rgbToHsl(p).h * BINS) % BINS];
        for (var i = 0; i < 3; i++)
            bin[i] += p[i] * chroma;
        bin[3] += chroma;
    });
    var best = bins.reduce(function (a, c) { return c[3] > a[3] ? c : a; });
    if (best[3] / pixels.length < 0.005)
        return { h: 0, s: 0 };
    var hsl = rgbToHsl(best.slice(0, 3).map(function (v) { return v / best[3]; }));
    return { h: hsl.h, s: Math.min(hsl.s, 0.85) };
}

// Hue at the lightness nearest mid-tone that reaches `target` against `lum`.
function tone(hue, sat, lum, target, lighter) {
    for (var i = 50; i < 100; i++) {
        var rgb = hslToRgb(hue, sat, lighter ? i / 100 : 1 - i / 100);
        // Compare what is displayed: the color after rounding to 8 bits.
        if (contrast(luminance(fromHex(toHex(rgb))), lum) >= target)
            return rgb;
    }
    return lighter ? [1, 1, 1] : [0, 0, 0];
}

function scheme(pixels, accent, base, dark, target) {
    var text = hslToRgb(accent.h, Math.min(accent.s, 0.3), dark ? 0.96 : 0.08);
    var surface = hslToRgb(base.h, Math.min(base.s, 0.4), dark ? 0.10 : 0.94);
    var textLum = luminance(text);
    var worst, ratio, scrim = 0;
    for (;; scrim += 0.05) {
        worst = percentile(pixels.map(function (p) {
            return luminance(blend(p, surface, scrim));
        }), dark ? 1 - OUTLIERS : OUTLIERS);
        ratio = contrast(textLum, worst);
        if (ratio >= target * HEADROOM || scrim >= MAX_SCRIM)
            break;
    }
    return { dark: dark, text: text, surface: surface, scrim: scrim, worst: worst, ratio: ratio };
}

// image: { data: RGBA bytes, width, height }, formRect in image pixels.
// previous: last result, or null. Returns null while there is nothing to sample.
function derive(image, formRect, target, previous) {
    var all = collect(image, { x: 0, y: 0, width: image.width, height: image.height });
    if (all.length === 0)
        return null;
    var behind = collect(image, formRect);
    if (behind.length === 0)
        behind = all;

    target = Math.max(3, Math.min(7, target || 4.5));
    var accent = dominantHue(all);
    var base = dominantHue(behind);
    var onDark = scheme(behind, accent, base, true, target);
    var onLight = scheme(behind, accent, base, false, target);
    var saving = onDark.scrim - onLight.scrim;
    var dark;
    if (previous)
        dark = previous.dark ? saving < FLIP_MARGIN : saving <= -FLIP_MARGIN;
    else
        dark = Math.abs(saving) < 0.01 ? onDark.ratio >= onLight.ratio : saving < 0;
    var s = dark ? onDark : onLight;

    var text = toHex(s.text);
    var surface = toHex(s.surface);
    // Colors also sit on surface-tinted fields, so cover whichever is harder to read on.
    var lum = (dark ? Math.max : Math.min)(s.worst, luminance(s.surface));
    var accentHex = toHex(tone(accent.h, accent.s, lum, target, dark));
    var muted = toHex(tone(accent.h, accent.s * 0.4, lum, target, dark));

    return {
        dark: dark,
        scrim: s.scrim,
        colors: {
            TimeTextColor: text,
            FormBackgroundColor: surface,
            BackgroundColor: surface,
            DimBackgroundColor: surface,
            LoginFieldBackgroundColor: surface,
            PasswordFieldBackgroundColor: surface,
            LoginFieldTextColor: text,
            PasswordFieldTextColor: text,
            UserIconColor: accentHex,
            PasswordIconColor: accentHex,
            PlaceholderTextColor: muted,
            WarningColor: toHex(tone(0, 0.9, lum, target, dark)),
            LoginButtonTextColor: text,
            LoginButtonBackgroundColor: surface,
            SystemButtonsIconsColor: accentHex,
            SessionButtonTextColor: accentHex,
            VirtualKeyboardButtonTextColor: accentHex,
            DropdownTextColor: text,
            DropdownSelectedBackgroundColor: toHex(tone(accent.h, accent.s, luminance(s.text), target, !dark)),
            DropdownBackgroundColor: toHex(hslToRgb(base.h, Math.min(base.s, 0.4), dark ? 0.16 : 0.90)),
            HighlightTextColor: surface,
            HighlightBackgroundColor: accentHex,
            HighlightBorderColor: accentHex,
            HoverUserIconColor: text,
            HoverPasswordIconColor: text,
            HoverSystemButtonsIconsColor: text,
            HoverSessionButtonTextColor: text,
            HoverVirtualKeyboardButtonTextColor: text
        }
    };
}
