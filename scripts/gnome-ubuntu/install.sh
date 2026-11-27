#!/usr/bin/env bash
# GNOME Ubuntu: Ubuntu's GNOME look (Yaru, dock, fonts, tiling) on Arch.
# Safe to re-run: packages are --needed, and settings are just set again.

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../../lib/distro-detect.sh"
source "$SCRIPT_DIR/settings.sh"

MARKER_DIR="$HOME/.local/share/gnome-ubuntu"
AUTOSTART="$HOME/.config/autostart/gnome-ubuntu-settings.desktop"

# no-overview comes from the CachyOS repo, the rest from the AUR; paru does both
PACKAGES=(
    gnome-shell-extension-no-overview
    gnome-shell-extension-dash-to-dock
    gnome-shell-extension-appindicator
    gnome-shell-extension-desktop-icons-ng
    gnome-shell-extension-tiling-assistant
    yaru-gtk-theme
    yaru-gnome-shell-theme
    yaru-icon-theme
    ttf-ubuntu-font-family
    gnome-tweaks
)

if [[ "$DISTRO_TYPE" != "arch" ]]; then
    print_error "GNOME Ubuntu is for Arch-based distros; Ubuntu already looks like this."
    exit 1
fi
if [[ "$XDG_CURRENT_DESKTOP" != *GNOME* || -z "$DBUS_SESSION_BUS_ADDRESS" ]]; then
    print_error "Run this from a GNOME desktop session (not SSH or a TTY)."
    exit 1
fi
if ! command -v paru &>/dev/null; then
    print_error "paru is required (CachyOS ships it): sudo pacman -S paru"
    exit 1
fi

init_sudo

print_status "Installing packages..."
failed=()
for pkg in "${PACKAGES[@]}"; do
    paru -S --noconfirm --needed "$pkg" || failed+=("$pkg")
done
[[ ${#failed[@]} -eq 0 ]] || print_warning "Failed to install: ${failed[*]}"

# gnome-extensions enable only works for extensions the running shell has
# loaded; one installed a moment ago is added to the list GNOME Shell enables
# at the next login instead.
print_status "Enabling extensions..."
gsettings set org.gnome.shell disable-user-extensions false
for uuid in "${EXTENSIONS[@]}"; do
    gnome-extensions enable "$uuid" 2>/dev/null && continue
    list=$(gsettings get org.gnome.shell enabled-extensions)
    [[ "$list" == *"'$uuid'"* ]] && continue
    case "$list" in
        "@as []"|"[]") list="['$uuid']" ;;
        *)             list="${list%]}, '$uuid']" ;;
    esac
    gsettings set org.gnome.shell enabled-extensions "$list" || print_warning "Could not enable $uuid"
done

print_status "Applying Ubuntu GNOME settings..."
apply_settings

# dash-to-dock's Show Apps button uses view-app-grid-<session mode>-symbolic.
# Yaru ships only the "ubuntu" variant; a normal session runs as "user".
if [[ -f /usr/share/icons/cachyos.svg ]]; then
    icon_dir="$HOME/.local/share/icons/Yaru/scalable/actions"
    mkdir -p "$icon_dir"
    cp /usr/share/icons/cachyos.svg "$icon_dir/view-app-grid-user-symbolic.svg"
    gtk-update-icon-cache -f "$HOME/.local/share/icons/Yaru" &>/dev/null
fi

# A copy, so the autostart doesn't depend on where this repo lives
mkdir -p "$MARKER_DIR" "$(dirname "$AUTOSTART")"
cp "$SCRIPT_DIR/settings.sh" "$MARKER_DIR/settings.sh"
cat > "$AUTOSTART" <<EOF
[Desktop Entry]
Type=Application
Name=GNOME Ubuntu Settings
Exec=bash "$MARKER_DIR/settings.sh" --login
NoDisplay=true
X-GNOME-Autostart-enabled=true
EOF
touch "$MARKER_DIR/installed"

echo ""
print_success "Ubuntu GNOME defaults applied. Log out and back in to finish."
[[ ${#failed[@]} -eq 0 ]]
