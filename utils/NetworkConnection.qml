pragma Singleton

import QtQuick
import Caelestia
import Caelestia.I18n
import qs.services

QtObject {
    id: root

    // NetworkManager switches connections when activation starts. Keep the
    // current connection while asking for a new network's credentials.
    function handleConnect(network, session, onPasswordNeeded): void {
        connectToNetwork(network, session, onPasswordNeeded);
    }

    function requestPassword(network, session, onPasswordNeeded): void {
        if (session && session.network) {
            session.network.pendingNetwork = network;
            session.network.showPasswordDialog = true;
        } else if (onPasswordNeeded) {
            onPasswordNeeded(network);
        } else {
            Toaster.toast(Tr.tr("Wi-Fi password required"), Tr.tr("Enter a password for %1 in the network settings.").arg(network.ssid), "wifi_lock");
        }
    }

    function showError(network, result): void {
        Toaster.toast(Tr.tr("Wi-Fi connection failed"), "%1: %2".arg(network.ssid).arg(result?.error?.trim() || Tr.tr("Unknown connection error")), "wifi_off");
    }

    function connectToNetwork(network, session, onPasswordNeeded): void {
        if (!network)
            return;

        if (network.isSecure && !Nmcli.hasSavedProfile(network.ssid)) {
            requestPassword(network, session, onPasswordNeeded);
            return;
        }

        Nmcli.connectToNetwork(network.ssid, "", network.bssid, result => {
            if (result.success)
                return;
            if (network.isSecure && result.needsPassword)
                requestPassword(network, session, onPasswordNeeded);
            else
                showError(network, result);
        });
    }

    function connectWithPassword(network, password, onResult): void {
        if (!network)
            return;

        Nmcli.connectToNetwork(network.ssid, password || "", network.bssid || "", result => {
            // Never echo a supplied password through an nmcli validation error.
            const safeResult = Object.assign({}, result, {
                error: password ? (result.error || "").split(password).join("[redacted]") : result.error
            });
            if (!safeResult.success)
                showError(network, safeResult);
            if (onResult)
                onResult(safeResult);
        });
    }
}
