// SPDX-License-Identifier: MIT

import QtQuick
import QtQuick.Shapes
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as Plasma5Support
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    property string acOnline: ""
    property string batteryStatus: ""
    property string batteryPower: ""
    property string batteryCapacity: ""
    readonly property bool externalOnly: acOnline === "1" && batteryPower === "0"
        && (batteryStatus === "Not charging" || batteryStatus === "Full")

    function refresh() {
        if (reader.connectedSources.length === 0)
            reader.connectSource(reader.command)
    }

    function readState(output) {
        const fields = {}
        for (const line of output.split("\n")) {
            const equals = line.indexOf("=")
            if (equals > 0)
                fields[line.slice(0, equals)] = line.slice(equals + 1)
        }
        acOnline = fields.POWER_SUPPLY_ONLINE ?? ""
        batteryStatus = fields.POWER_SUPPLY_STATUS ?? ""
        batteryPower = fields.POWER_SUPPLY_POWER_NOW ?? ""
        batteryCapacity = fields.POWER_SUPPLY_CAPACITY ?? ""
    }

    Plasmoid.status: externalOnly ? PlasmaCore.Types.ActiveStatus : PlasmaCore.Types.HiddenStatus
    Plasmoid.icon: "network-connect-symbolic"
    preferredRepresentation: fullRepresentation
    activationTogglesExpanded: false
    toolTipMainText: "パススルー給電"
    toolTipSubText: {
        const capacity = batteryCapacity === "" ? "不明" : batteryCapacity + "%"
        return "外部電源で動作中。バッテリーの充放電は検出されていません。\n"
            + "バッテリー残量 " + capacity + "　充放電電力 0 W"
    }

    fullRepresentation: Item {
        Shape {
            anchors.centerIn: parent
            width: 22
            height: 22
            scale: Math.min(parent.width, parent.height) / width
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeWidth: 1.8
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin
                strokeColor: Kirigami.Theme.positiveTextColor
                fillColor: "transparent"

                PathSvg {
                    path: "M8 3.5 V8 M14 3.5 V8 M6 8 H16 V11 Q16 16 11 16 Q6 16 6 11 Z M11 16 V19"
                }
            }
        }
    }

    Plasma5Support.DataSource {
        id: reader
        readonly property string command: "/usr/bin/cat /sys/class/power_supply/AC/uevent /sys/class/power_supply/BAT0/uevent"
        engine: "executable"
        connectedSources: []
        onNewData: (sourceName, data) => {
            disconnectSource(sourceName)
            root.readState(Number(data["exit code"]) === 0 ? data.stdout : "")
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
