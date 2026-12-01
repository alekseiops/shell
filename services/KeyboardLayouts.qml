pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property var keyboard: Hypr.keyboard ?? Hypr.devices.keyboards[0] ?? null
    property var names: ({})
    readonly property var layouts: (keyboard?.layout ?? "").split(",").map((token, index) => {
        const code = token.trim();
        const variant = (keyboard?.lastIpcObject.variant ?? "").split(",")[index] ?? "";
        return {
            index,
            code,
            name: (names[code] ?? code.toUpperCase()) + (variant ? ` (${variant})` : "")
        };
    }).filter(layout => layout.code.length > 0)
    readonly property int activeIndex: {
        const index = keyboard?.lastIpcObject.active_layout_index;
        if (typeof index === "number" && index >= 0 && index < layouts.length)
            return index;
        return layouts.findIndex(layout => layout.code === Hypr.kbLayout);
    }
    readonly property string activeCode: layouts.find(layout => layout.index === activeIndex)?.code ?? Hypr.kbLayout

    function flag(code: string): string {
        // XKB layout identifiers that differ from ISO country codes.
        const aliases = {
            uk: "ua",
            ara: "sa",
            latam: "mx"
        };
        const country = (aliases[code] ?? code).toUpperCase();
        if (!/^[A-Z]{2}$/.test(country))
            return "";
        return String.fromCodePoint(...Array.from(country, c => 0x1f1e6 + c.charCodeAt(0) - 65));
    }

    function switchTo(index: int): void {
        if (switcher.running || !layouts.some(layout => layout.index === index))
            return;
        switcher.command = ["hyprctl", "switchxkblayout", "all", String(index)];
        switcher.running = true;
    }

    FileView {
        path: Quickshell.env("CAELESTIA_XKB_RULES_PATH") || "/usr/share/X11/xkb/rules/base.lst"
        onLoaded: {
            const section = text().match(/! layout\s*\n([\s\S]*?)(?=\n!|$)/);
            const result = {};
            for (const line of (section?.[1] ?? "").split("\n")) {
                const match = line.match(/^\s*(\S+)\s+(.+?)\s*$/);
                if (match)
                    result[match[1]] = match[2];
            }
            root.names = result;
        }
    }

    Process {
        id: switcher
    }
}
