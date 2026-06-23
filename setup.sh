#!/usr/bin/env bash
# Colemak Mod-DH + Angle mod at the Linux console (TTY). Caps->Backspace
# (stock colemak already maps it). Safe to re-run.
set -euo pipefail

echo "==> Locating stock colemak console keymap..."
stock="$(find /usr/share/kbd/keymaps -iname 'colemak*.map.gz' 2>/dev/null | head -1)"
[ -n "$stock" ] || { echo "ERROR: stock colemak keymap not found (install the 'kbd' package)"; exit 1; }
echo "    found: $stock"

echo "==> Building Colemak Mod-DH + Angle keymap..."
tmp="$(mktemp)"
cat > "$tmp" <<EOF
# Colemak Mod-DH + Angle = stock colemak with these keys relocated.
include "$stock"
# DH mod:
keycode 20 = +b
keycode 34 = +g
keycode 35 = +m
keycode 50 = +h
# Angle mod (left bottom row shifts left, Z wraps to B spot): Z X C V B -> x c d v z
keycode 44 = +x
keycode 45 = +c
keycode 46 = +d
keycode 47 = +v
keycode 48 = +z
EOF

echo "==> Validating it compiles..."
loadkeys -m "$tmp" >/dev/null

echo "==> Installing to /usr/share/kbd/keymaps/colemak-dh.map"
sudo install -Dm644 "$tmp" /usr/share/kbd/keymaps/colemak-dh.map
rm -f "$tmp"

echo "==> Loading it now..."
sudo loadkeys colemak-dh

echo "==> Persisting in /etc/vconsole.conf (survives reboot + login prompt)"
sudo touch /etc/vconsole.conf
sudo sed -i '/^KEYMAP=/d' /etc/vconsole.conf
echo 'KEYMAP=colemak-dh' | sudo tee -a /etc/vconsole.conf >/dev/null

echo "==> Applying via systemd (what runs at boot)..."
sudo systemctl restart systemd-vconsole-setup || true

cat <<DONE

DONE — Colemak Mod-DH + Angle is ACTIVE and persists across reboots,
including at the TTY login prompt.  Caps = Backspace.
Bottom-left row (physical Z X C V B) now types: x c d v z
Revert: sudo sed -i '/^KEYMAP=/d' /etc/vconsole.conf && sudo loadkeys us
DONE
