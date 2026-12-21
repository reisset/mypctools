#!/usr/bin/env bash
# What gnome-ubuntu changes. install.sh enables EXTENSIONS and applies
# SETTINGS; uninstall.sh disables the same extensions and resets the same keys.
# Run with --login by a one-shot autostart: on the first login after install,
# dash-to-dock and tiling-assistant initialise and reset some of their keys,
# so everything is applied once more, after they settle.

# shellcheck disable=SC2034  # used by install.sh and uninstall.sh
EXTENSIONS=(
    dash-to-dock@micxgx.gmail.com
    appindicatorsupport@rgcjonas.gmail.com
    ding@rastersoft.com
    tiling-assistant@leleat-on-github
    no-overview@fthx
)

# schema key value (the value is in GVariant syntax, as `gsettings get` prints it)
SETTINGS="
org.gnome.desktop.interface gtk-theme 'Yaru-dark'
org.gnome.desktop.interface icon-theme 'Yaru'
org.gnome.desktop.interface cursor-theme 'Yaru'
org.gnome.desktop.interface color-scheme 'prefer-dark'
org.gnome.desktop.interface accent-color 'orange'
org.gnome.desktop.interface font-name 'Ubuntu 11'
org.gnome.desktop.interface document-font-name 'Ubuntu 11'
org.gnome.desktop.interface monospace-font-name 'Ubuntu Mono 13'
org.gnome.desktop.interface font-antialiasing 'rgba'
org.gnome.desktop.interface enable-hot-corners false
org.gnome.desktop.peripherals.touchpad tap-to-click true
org.gnome.desktop.wm.preferences titlebar-font 'Ubuntu Bold 11'
org.gnome.desktop.wm.preferences titlebar-uses-system-font false
org.gnome.desktop.wm.preferences button-layout ':minimize,maximize,close'
org.gnome.desktop.wm.preferences action-middle-click-titlebar 'lower'
org.gnome.shell always-show-log-out true

# tiling-assistant replaces mutter's edge tiling; running both conflicts
org.gnome.mutter edge-tiling false
org.gnome.mutter dynamic-workspaces true
org.gnome.mutter workspaces-only-on-primary true

# Alt+Tab switches windows, not apps; Super+D shows the desktop; Super+Q closes
org.gnome.desktop.wm.keybindings close ['<Super>q', '<Alt>F4']
org.gnome.desktop.wm.keybindings switch-applications ['<Super>Tab']
org.gnome.desktop.wm.keybindings switch-applications-backward ['<Shift><Super>Tab']
org.gnome.desktop.wm.keybindings switch-windows ['<Alt>Tab']
org.gnome.desktop.wm.keybindings switch-windows-backward ['<Shift><Alt>Tab']
org.gnome.desktop.wm.keybindings show-desktop ['<Super>d']

org.gnome.shell.extensions.tiling-assistant tile-maximize ['<Super>Up']
org.gnome.shell.extensions.tiling-assistant restore-window ['<Super>Down']
org.gnome.shell.extensions.tiling-assistant tile-left-half ['<Super>Left']
org.gnome.shell.extensions.tiling-assistant tile-right-half ['<Super>Right']
org.gnome.shell.extensions.tiling-assistant enable-tiling-popup true
org.gnome.shell.extensions.tiling-assistant tiling-popup-all-workspace true
org.gnome.shell.extensions.tiling-assistant focus-hint 1
org.gnome.shell.extensions.tiling-assistant focus-hint-outline-style 1

# Never sleep on AC (Ubuntu's default)
org.gnome.settings-daemon.plugins.power sleep-inactive-ac-timeout 0
org.gnome.settings-daemon.plugins.power power-button-action 'interactive'
org.gnome.nautilus.icon-view default-zoom-level 'small'
org.gnome.nautilus.preferences open-folder-on-dnd-hover false

# File pickers (GTK 3 and 4): folders first, open in the app's current folder
org.gtk.Settings.FileChooser sort-directories-first true
org.gtk.Settings.FileChooser startup-mode 'cwd'
org.gtk.gtk4.Settings.FileChooser sort-directories-first true
org.gtk.gtk4.Settings.FileChooser startup-mode 'cwd'

org.gnome.shell.extensions.ding show-trash false
org.gnome.shell.extensions.ding show-volumes false
org.gnome.shell.extensions.ding start-corner 'bottom-right'
org.gnome.shell.extensions.ding icon-size 'small'
org.gnome.shell.extensions.ding arrangeorder 'DESCENDINGNAME'

org.gnome.shell.extensions.dash-to-dock dock-position 'LEFT'
org.gnome.shell.extensions.dash-to-dock extend-height true
org.gnome.shell.extensions.dash-to-dock dock-fixed false
org.gnome.shell.extensions.dash-to-dock autohide false
org.gnome.shell.extensions.dash-to-dock intellihide true
org.gnome.shell.extensions.dash-to-dock intellihide-mode 'ALL_WINDOWS'
org.gnome.shell.extensions.dash-to-dock dash-max-icon-size 48
org.gnome.shell.extensions.dash-to-dock icon-size-fixed true
org.gnome.shell.extensions.dash-to-dock show-trash true
org.gnome.shell.extensions.dash-to-dock show-mounts true
org.gnome.shell.extensions.dash-to-dock show-apps-at-top false
org.gnome.shell.extensions.dash-to-dock show-show-apps-button true
org.gnome.shell.extensions.dash-to-dock click-action 'minimize'
org.gnome.shell.extensions.dash-to-dock running-indicator-style 'DOTS'
org.gnome.shell.extensions.dash-to-dock custom-theme-shrink true
org.gnome.shell.extensions.dash-to-dock transparency-mode 'FIXED'
org.gnome.shell.extensions.dash-to-dock background-opacity 0.8
org.gnome.shell.extensions.dash-to-dock disable-overview-on-startup true
org.gnome.shell.extensions.dash-to-dock hot-keys false
org.gnome.shell.extensions.dash-to-dock shortcut ['']
org.gnome.shell.extensions.dash-to-dock scroll-action 'switch-workspace'
org.gnome.shell.extensions.dash-to-dock middle-click-action 'launch'
org.gnome.shell.extensions.dash-to-dock shift-click-action 'launch'
org.gnome.shell.extensions.dash-to-dock shift-middle-click-action 'minimize'
org.gnome.shell.extensions.dash-to-dock show-mounts-only-mounted false
org.gnome.shell.extensions.dash-to-dock show-mounts-network true
"

# Prints the keys this GNOME doesn't have (accent-color before GNOME 47, or
# an extension that failed to install)
apply_settings() {
    local schema key value skipped=()
    while read -r schema key value; do
        [[ -z "$schema" || "$schema" == "#"* ]] && continue
        gsettings set "$schema" "$key" "$value" 2>/dev/null || skipped+=("$key")
    done <<<"$SETTINGS"
    [[ ${#skipped[@]} -eq 0 ]] || echo "Not available here, skipped: ${skipped[*]}"
}

reset_settings() {
    local schema key _
    while read -r schema key _; do
        [[ -z "$schema" || "$schema" == "#"* ]] && continue
        gsettings reset "$schema" "$key" 2>/dev/null
    done <<<"$SETTINGS"
}

if [[ "${BASH_SOURCE[0]}" == "$0" && "${1:-}" == "--login" ]]; then
    sleep 8
    apply_settings
    rm -f "$HOME/.config/autostart/gnome-ubuntu-settings.desktop"
fi
