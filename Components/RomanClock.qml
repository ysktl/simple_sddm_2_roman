// Config created by Keyitdev https://github.com/Keyitdev/sddm-astronaut-theme
// Copyright (C) 2022-2025 Keyitdev
// Based on https://github.com/MarianArlt/sddm-sugar-dark
// Distributed under the GPLv3+ License https://www.gnu.org/licenses/gpl-3.0.html

import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: romanClock
    
    width: parent.width / 2
    height: width
    
    property var romanNumerals: ["XII", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI"]
    property int currentHour: 0
    property int currentMinute: 0
    property int currentSeconds: 0
    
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
        width: Math.min(parent.width, parent.height) * 0.8
        height: width
        radius: width / 2
        color: "transparent"
        border.color: "black"
        border.width: 3
        
        // Roman numerals around the circle
        Repeater {
            model: 12
            Label {
                property real angle: (index * 30 - 90) * Math.PI / 180
                property real radius: clockFace.width / 2 - 40
                
                x: clockFace.width / 2 + radius * Math.cos(angle) - width / 2
                y: clockFace.height / 2 + radius * Math.sin(angle) - height / 2
                
                text: romanNumerals[index]
                font.pointSize: root.font.pointSize * 1.2
                font.bold: true
                color: "black"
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
            color: "black"
            transformOrigin: Item.Bottom
            rotation: (currentHour * 30) + (currentMinute * 0.5)
            
            Rectangle {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: parent.height / 4
                width: parent.width * 1.8
                height: parent.width * 1.8
                radius: width / 2
                color: "black"
            }
        }
        
        // Minute hand
        Rectangle {
            id: minuteHand
            x: clockFace.width / 2 - width / 2
            y: clockFace.height / 2 - height
            width: 2
            height: clockFace.width * 0.35
            color: "black"
            transformOrigin: Item.Bottom
            rotation: currentMinute * 6
        }
        
        // Seconds hand
        Rectangle {
            id: secondsHand
            x: clockFace.width / 2 - width / 2
            y: clockFace.height / 2 - height
            width: 1
            height: clockFace.width * 0.4
            color: "red"
            transformOrigin: Item.Bottom
            rotation: currentSeconds * 6
        }
        
        // Center dot
        Rectangle {
            anchors.centerIn: parent
            width: 8
            height: 8
            radius: 4
            color: "black"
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
        // color: config.DateTextColor
        color: "black"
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