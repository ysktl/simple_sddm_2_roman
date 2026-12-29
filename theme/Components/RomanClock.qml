// Config created by Keyitdev https://github.com/Keyitdev/sddm-astronaut-theme
// Copyright (C) 2022-2025 Keyitdev
// Based on https://github.com/MarianArlt/sddm-sugar-dark
// Distributed under the GPLv3+ License https://www.gnu.org/licenses/gpl-3.0.html

import QtQuick 2.15
import QtQuick.Controls 2.15

import "clocklogic.js" as ClockLogic

Item {
    id: romanClock

    width: parent.width / 2
    height: width

    property var romanNumerals: ClockLogic.romanNumerals
    property int currentHour: 0
    property int currentMinute: 0
    property int currentSeconds: 0

    // Numerals sit this far in from the face edge.
    property int numeralInset: config.ClockNumeralInset

    // Visible on the theme's (dark) background; seconds hand keeps a distinct accent.
    property color clockColor: root.colors.TimeTextColor
    property color secondsColor: root.colors.HighlightBackgroundColor || "red"

    function updateTime() {
        var now = new Date()
        currentHour = now.getHours() % 12
        currentMinute = now.getMinutes()
        currentSeconds = now.getSeconds()
    }

    // Clock face circle
    Rectangle {
        id: clockFace
        anchors.centerIn: parent
        width: Math.min(parent.width, parent.height) * config.ClockSize
        height: width
        radius: width / 2
        color: "transparent"
        border.color: romanClock.clockColor
        border.width: config.ClockBorderWidth

        // Roman numerals around the circle
        Repeater {
            model: 12
            Label {
                id: numeralLabel
                property var pos: ClockLogic.numeralPos(index, clockFace.width, clockFace.height,
                                                        romanClock.numeralInset, width, height)
                x: pos.x
                y: pos.y

                text: romanClock.romanNumerals[index]
                font.pointSize: root.font.pointSize * 1.2
                font.bold: true
                color: romanClock.clockColor
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        // Hour hand
        Rectangle {
            id: hourHand
            x: clockFace.width / 2 - width / 2
            y: clockFace.height / 2 - height
            width: 4
            height: clockFace.width * 0.25
            color: romanClock.clockColor
            transformOrigin: Item.Bottom
            rotation: ClockLogic.hourHandRotation(romanClock.currentHour, romanClock.currentMinute)

            Rectangle {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: parent.height / 4
                width: parent.width * 1.8
                height: parent.width * 1.8
                radius: width / 2
                color: romanClock.clockColor
            }
        }

        // Minute hand
        Rectangle {
            id: minuteHand
            x: clockFace.width / 2 - width / 2
            y: clockFace.height / 2 - height
            width: 2
            height: clockFace.width * 0.35
            color: romanClock.clockColor
            transformOrigin: Item.Bottom
            rotation: ClockLogic.minuteHandRotation(romanClock.currentMinute)
        }

        // Seconds hand
        Rectangle {
            id: secondsHand
            x: clockFace.width / 2 - width / 2
            y: clockFace.height / 2 - height
            width: 1
            height: clockFace.width * 0.4
            color: romanClock.secondsColor
            transformOrigin: Item.Bottom
            rotation: ClockLogic.secondsHandRotation(romanClock.currentSeconds)
        }

        // Center dot
        Rectangle {
            anchors.centerIn: parent
            width: 8
            height: 8
            radius: 4
            color: romanClock.clockColor
        }
    }

    // Digital time display below clock
    Label {
        id: digitalTime
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: clockFace.bottom
        anchors.topMargin: 20

        font.pointSize: root.font.pointSize * 2
        font.bold: true
        color: romanClock.clockColor
        renderType: Text.QtRendering

        function updateDigitalTime() {
            text = new Date().toLocaleTimeString(Qt.locale(config.Locale), config.HourFormat == "long" ? Locale.LongFormat : config.HourFormat !== "" ? config.HourFormat : Locale.ShortFormat)
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: {
            updateTime()
            digitalTime.updateDigitalTime()
        }
    }

    Component.onCompleted: {
        updateTime()
        digitalTime.updateDigitalTime()
    }
}
