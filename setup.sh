#!/usr/bin/env bash
# Exact Colemak Mod-DH at the Linux console (TTY) + Caps->Backspace.
# Run as a normal user:  bash setup.sh   (it uses sudo where needed)
# Safe to re-run.
set -euo pipefail

echo "==> Building Colemak Mod-DH console keymap..."
tmp="$(mktemp)"
cat > "$tmp" <<'EOF'
# Colemak Mod-DH for the Linux console = stock 'colemak' + the 6 keys DH relocates.
# Also remaps CapsLock (keycode 58) to BackSpace.
include "colemak"
keycode 20 = +b
keycode 34 = +g
keycode 35 = +m
keycode 47 = +d
keycode 48 = +v
keycode 50 = +h
keycode 58 = BackSpace
EOF

echo "==> Installing to /usr/share/kbd/keymaps/colemak-dh.map"
sudo install -Dm644 "$tmp" /usr/share/kbd/keymaps/colemak-dh.map
rm -f "$tmp"

echo "==> Test-loading it now..."
sudo loadkeys colemak-dh

echo "==> Persisting in /etc/vconsole.conf (KEYMAP=colemak-dh)"
sudo touch /etc/vconsole.conf
sudo sed -i '/^KEYMAP=/d' /etc/vconsole.conf
echo 'KEYMAP=colemak-dh' | sudo tee -a /etc/vconsole.conf >/dev/null

echo "==> Applying via systemd (what runs at boot)..."
sudo systemctl restart systemd-vconsole-setup || true

cat <<DONE

DONE — Colemak Mod-DH is ACTIVE now and will survive reboot,
including at the TTY login prompt.

Quick check (type these physical QWERTY keys, should produce):
  T->b  G->g  H->m  V->d  B->v  M->h   and  CapsLock -> Backspace

NOTE: your login password is now typed in Colemak-DH at the prompt.
To revert: sudo sed -i '/^KEYMAP=/d' /etc/vconsole.conf && sudo loadkeys us
DONE
