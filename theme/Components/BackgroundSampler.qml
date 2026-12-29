// Renders `source` into a thumbnail, reads its pixels and derives a palette.
// Sampling the rendered item covers images, GIFs and videos alike.

import QtQuick 2.15

import "palette.js" as Palette

Canvas {
    id: sampler

    required property Item source
    required property Item panel
    // The source has something to show.
    required property bool ready
    // The source changes over time, so keep sampling.
    required property bool moving
    property real targetContrast: 4.5

    // Palette.derive() result, null until the first successful sample.
    property var result: null
    property var grab: null

    width: 64
    height: 36
    // An invisible Canvas never paints.
    opacity: 0

    function schedule() {
        if (ready)
            timer.restart()
    }

    onReadyChanged: schedule()
    Component.onCompleted: schedule()

    Connections {
        target: sampler.source
        function onWidthChanged() { sampler.schedule() }
        function onHeightChanged() { sampler.schedule() }
    }

    Timer {
        id: timer
        interval: sampler.moving && sampler.result ? 5000 : 100
        repeat: sampler.moving
        onTriggered: sampler.source.grabToImage(function (grabbed) {
            sampler.grab = grabbed
            sampler.loadImage(grabbed.url)
            sampler.requestPaint()
        }, Qt.size(sampler.width, sampler.height))
    }

    onPaint: {
        if (!grab)
            return
        var ctx = getContext("2d")
        ctx.clearRect(0, 0, width, height)
        ctx.drawImage(grab.url, 0, 0)
        var pixels = ctx.getImageData(0, 0, width, height)
        unloadImage(grab.url)
        grab = null

        var sx = width / source.width
        var sy = height / source.height
        var rect = panel.mapToItem(source, 0, 0, panel.width, panel.height)
        var derived = Palette.derive(
            { data: pixels.data, width: width, height: height },
            Qt.rect(rect.x * sx, rect.y * sy, rect.width * sx, rect.height * sy),
            targetContrast, result)
        if (derived) {
            result = derived
            console.info("Adaptive colors:", derived.dark ? "dark" : "light",
                         "scrim", derived.scrim.toFixed(2), JSON.stringify(derived.colors))
        }
    }
}
