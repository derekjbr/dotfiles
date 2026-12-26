#!/usr/bin/env python3

import subprocess
import shlex
import threading
import os
import tempfile
import gi

gi.require_version("Gtk", "4.0")
gi.require_version("Gtk4LayerShell", "1.0")

from gi.repository import Gtk, Gtk4LayerShell, GLib, Gdk

CSS = """
window {
    background: transparent;
}

.panel {
    background: rgba(23, 37, 30, 0.88);
    border: 1px solid rgba(100, 132, 94, 0.65);
    border-radius: 14px;
    padding: 12px;
}

.title {
    color: #E6E8D9;
    font-size: 16px;
    font-weight: 800;
}

.subtitle {
    color: #A9B99F;
    font-size: 11px;
}

.section {
    color: #A9B99F;
    font-size: 10px;
    font-weight: 800;
    letter-spacing: 1px;
}

.network {
    background: #293B30;
    color: #E6E8D9;
    border: 1px solid transparent;
    border-radius: 9px;
    padding: 10px;
    font-weight: 700;
}

.network:hover {
    background: #688767;
    border-color: #829B77;
}

.network:disabled {
    color: #879487;
}

.current {
    background: #354B39;
    border-color: #64845E;
}

.action {
    background: #293B30;
    color: #E6E8D9;
    border: 1px solid #3D5544;
    border-radius: 9px;
    padding: 8px 12px;
}

.action:hover {
    background: #688767;
}

.status {
    color: #A9B99F;
    font-size: 11px;
}

switch:checked {
    background: #64845E;
}

entry {
    background: #293B30;
    color: #E6E8D9;
    border: 1px solid #64845E;
    border-radius: 8px;
}
"""

def run_nm(*args, timeout=10):
    return subprocess.run(
        ["nmcli", *args],
        text=True,
        capture_output=True,
        timeout=timeout
    )

def get_device():
    result = run_nm("-t", "-f", "DEVICE,TYPE,STATE", "device", "status")
    for line in result.stdout.splitlines():
        parts = line.split(":")
        if len(parts) >= 3 and parts[1] == "wifi":
            if not parts[0].startswith("p2p-"):
                return parts[0]
    return None

def unescape(value):
    result = []
    escaped = False
    for char in value:
        if escaped:
            result.append(char)
            escaped = False
        elif char == "\\":
            escaped = True
        else:
            result.append(char)
    if escaped:
        result.append("\\")
    return "".join(result)

def get_networks():
    result = run_nm(
        "-t", "--escape", "yes",
        "-f", "IN-USE,SSID,SIGNAL,SECURITY",
        "device", "wifi", "list"
    )

    networks = []
    for line in result.stdout.splitlines():
        fields = []
        current = []
        escaped = False

        for char in line:
            if escaped:
                current.append(char)
                escaped = False
            elif char == "\\":
                escaped = True
            elif char == ":":
                fields.append("".join(current))
                current = []
            else:
                current.append(char)
        fields.append("".join(current))

        if len(fields) < 4:
            continue

        active, ssid, signal, security = fields[:4]
        ssid = unescape(ssid)

        if not ssid or ssid == "--":
            continue

        networks.append({
            "active": active == "*",
            "ssid": ssid,
            "signal": signal,
            "security": security
        })

    return networks

class WifiPanel(Gtk.ApplicationWindow):
    def __init__(self, app):
        super().__init__(application=app)

        self.device = get_device()
        self.set_title("Eldergrove Wi-Fi")
        self.set_default_size(330, 420)
        self.set_resizable(False)

        Gtk4LayerShell.init_for_window(self)
        Gtk4LayerShell.set_namespace(self, "eldergrove-wifi")
        Gtk4LayerShell.set_layer(self, Gtk4LayerShell.Layer.TOP)
        Gtk4LayerShell.set_anchor(self, Gtk4LayerShell.Edge.TOP, True)
        Gtk4LayerShell.set_anchor(self, Gtk4LayerShell.Edge.RIGHT, True)
        Gtk4LayerShell.set_margin(self, Gtk4LayerShell.Edge.TOP, 68)
        Gtk4LayerShell.set_margin(self, Gtk4LayerShell.Edge.RIGHT, 12)
        Gtk4LayerShell.set_keyboard_mode(
            self, Gtk4LayerShell.KeyboardMode.ON_DEMAND
        )
        Gtk4LayerShell.set_exclusive_zone(self, -1)

        self.add_css()

        outer = Gtk.Box(orientation=Gtk.Orientation.VERTICAL, spacing=10)
        outer.add_css_class("panel")
        self.set_child(outer)

        header = Gtk.Box(spacing=8)
        title = Gtk.Label(label="Wi-Fi")
        title.add_css_class("title")
        title.set_xalign(0)
        header.append(title)

        header.append(Gtk.Box(hexpand=True))

        close = Gtk.Button(label="✕")
        close.add_css_class("action")
        close.connect("clicked", lambda *_: self.close())
        header.append(close)
        outer.append(header)

        toggle_row = Gtk.Box(spacing=10)
        toggle_label = Gtk.Label(label="Wireless")
        toggle_label.add_css_class("status")
        toggle_label.set_xalign(0)
        toggle_label.set_hexpand(True)
        toggle_row.append(toggle_label)

        self.toggle = Gtk.Switch()
        self.toggle.set_active(
            run_nm("radio", "wifi").stdout.strip() == "enabled"
        )
        self.toggle.connect("state-set", self.toggle_wifi)
        toggle_row.append(self.toggle)
        outer.append(toggle_row)

        self.connection_label = Gtk.Label()
        self.connection_label.add_css_class("subtitle")
        self.connection_label.set_xalign(0)
        outer.append(self.connection_label)

        divider = Gtk.Separator()
        outer.append(divider)

        section = Gtk.Label(label="AVAILABLE NETWORKS")
        section.add_css_class("section")
        section.set_xalign(0)
        outer.append(section)

        self.network_box = Gtk.Box(
            orientation=Gtk.Orientation.VERTICAL, spacing=6
        )
        outer.append(self.network_box)

        footer = Gtk.Box(spacing=8)
        refresh = Gtk.Button(label="↻ Refresh")
        refresh.add_css_class("action")
        refresh.connect("clicked", self.refresh_networks)
        footer.append(refresh)

        footer.append(Gtk.Box(hexpand=True))

        self.status_label = Gtk.Label(label="")
        self.status_label.add_css_class("status")
        self.status_label.set_width_chars(14)
        self.status_label.set_max_width_chars(18)
        self.status_label.set_ellipsize(3)
        self.status_label.set_tooltip_text("")
        footer.append(self.status_label)
        outer.append(footer)

        self.refresh_networks()


    def add_css(self):
        provider = Gtk.CssProvider()
        provider.load_from_string(CSS)
        Gtk.StyleContext.add_provider_for_display(
            Gdk.Display.get_default(),
            provider,
            Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION
        )

    def on_key(self, controller, keyval, keycode, state):
        if keyval == Gdk.KEY_Escape:
            self.close()
            return True
        return False

    def toggle_wifi(self, switch, state):
        run_nm("radio", "wifi", "on" if state else "off")
        GLib.timeout_add(700, self.refresh_networks)
        return False

    def refresh_networks(self, *_):
        self.device = get_device()

        while child := self.network_box.get_first_child():
            self.network_box.remove(child)

        enabled = run_nm("radio", "wifi").stdout.strip() == "enabled"

        if not enabled:
            self.connection_label.set_text("Wi-Fi is turned off")
            self.status_label.set_text("Disabled")
            return

        networks = get_networks()
        connected = next(
            (network for network in networks if network["active"]), None
        )

        if connected:
            self.connection_label.set_text(
                f"Connected to {connected['ssid']} · "
                f"{connected['signal']}% signal"
            )
        else:
            self.connection_label.set_text("Not connected")

        if not networks:
            label = Gtk.Label(label="No networks found")
            label.add_css_class("status")
            self.network_box.append(label)

        for network in networks[:12]:
            signal = int(network["signal"] or 0)
            icon = "▂▄▆█" if signal >= 70 else (
                "▂▄▆_" if signal >= 40 else "▂▄__"
            )
            marker = "✓  " if network["active"] else ""
            lock = "  ·  Secured" if network["security"] else "  ·  Open"

            button = Gtk.Button(
                label=f"{marker}{network['ssid']}\n"
                      f"{icon}  {signal}%{lock}"
            )
            button.add_css_class("network")
            if network["active"]:
                button.add_css_class("current")

            button.set_halign(Gtk.Align.FILL)
            button.connect("clicked", self.connect_network, network)
            self.network_box.append(button)

        self.status_label.set_text(f"{len(networks)} networks")

    def connect_network(self, button, network):
        ssid = network["ssid"]

        if network["active"]:
            self.status_label.set_text("Already connected")
            return

        if not self.device:
            self.status_label.set_text("No Wi-Fi device found")
            return

        command = (
            f"nmcli --ask device wifi connect {shlex.quote(ssid)} "
            f"ifname {shlex.quote(self.device)}; "
            "result=$?; echo; "
            'if [ "$result" -eq 0 ]; then '
            "echo 'Connected successfully.'; "
            "else echo 'Connection failed.'; fi; "
            'read -r -p "Press Enter to close..."'
        )

        try:
            subprocess.Popen(
                [
                    "wezterm", "start", "--always-new-process",
                    "--", "bash", "-lc", command
                ],
                start_new_session=True
            )
            self.status_label.set_text(f"Opening terminal for {ssid}")
        except Exception as exc:
            self.status_label.set_text("Could not open WezTerm")
            print(f"Wi-Fi terminal launch failed: {exc}")

class WifiApp(Gtk.Application):
    def __init__(self):
        super().__init__(application_id="com.eldergrove.WifiPanel")

    def do_activate(self):
        window = WifiPanel(self)
        window.present()

app = WifiApp()
app.run(None)
