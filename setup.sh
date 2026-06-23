#!/usr/bin/env bash
# Exact Colemak Mod-DH at the Linux console (TTY). Caps->Backspace included
# (stock colemak already maps it). Run:  curl ... | bash   — safe to re-run.
set -euo pipefail

echo "==> Locating stock colemak console keymap..."
stock="$(find /usr/share/kbd/keymaps -iname 'colemak*.map.gz' 2>/dev/null | head -1)"
[ -n "$stock" ] || { echo "ERROR: stock colemak keymap not found (install the 'kbd' package)"; exit 1; }
echo "    found: $stock"

echo "==> Building Colemak Mod-DH keymap (stock + 6 relocated keys)..."
tmp="$(mktemp)"
cat > "$tmp" <<EOF
# Colemak Mod-DH = stock colemak + the 6 keys the DH mod relocates.
include "$stock"
keycode 20 = +b
keycode 34 = +g
keycode 35 = +m
keycode 47 = +d
keycode 48 = +v
keycode 50 = +h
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

DONE — Colemak Mod-DH is ACTIVE now and persists across reboots,
including at the TTY login prompt.  Caps = Backspace.
Check:  T->b  G->g  H->m  V->d  B->v  M->h
Revert: sudo sed -i '/^KEYMAP=/d' /etc/vconsole.conf && sudo loadkeys us
DONE
