#!/bin/bash
# install.sh - Installer for ZSH History Manager
# One-liner: curl -fsSL https://cdn.jsdelivr.net/gh/iameswan/zsh_hist_mgr@main/install.sh | bash
# Override download base: export ZSH_HIST_MGR_REPO_BASE='https://raw.githubusercontent.com/iameswan/zsh_hist_mgr/main'

INSTALL_DIR="$HOME/.zsh_hist_mgr"
ZSHENV="$HOME/.zshenv"
REPO_JSdelivr="https://cdn.jsdelivr.net/gh/iameswan/zsh_hist_mgr@main"
REPO_RAW="https://raw.githubusercontent.com/iameswan/zsh_hist_mgr/main"

echo "Installing ZSH History Manager..."

mkdir -p "$INSTALL_DIR"

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
if [ -n "${ZSH_HIST_MGR_REPO_BASE:-}" ]; then
  curl -fsSL "${ZSH_HIST_MGR_REPO_BASE}/zsh_hist_mgr.sh" -o "$tmp" || exit 1
elif curl -fsSL "${REPO_JSdelivr}/zsh_hist_mgr.sh" -o "$tmp" 2>/dev/null; then
  :
else
  rm -f "$tmp"
  echo "Note: jsDelivr CDN unavailable, trying raw.githubusercontent.com..." >&2
  curl -fsSL "${REPO_RAW}/zsh_hist_mgr.sh" -o "$tmp" || exit 1
fi
mv "$tmp" "$INSTALL_DIR/zsh_hist_mgr.sh"
trap - EXIT
chmod +x "$INSTALL_DIR/zsh_hist_mgr.sh"

if ! grep -q "zsh_hist_mgr.sh" "$ZSHENV" 2>/dev/null; then
    echo "" >> "$ZSHENV"
    echo "# ZSH History Manager" >> "$ZSHENV"
    echo "[[ -f \"$INSTALL_DIR/zsh_hist_mgr.sh\" ]] && source \"$INSTALL_DIR/zsh_hist_mgr.sh\"" >> "$ZSHENV"
fi

cat > "$INSTALL_DIR/uninstall.sh" << 'EOUNINSTALL'
#!/bin/bash
echo "Uninstalling ZSH History Manager..."
sed -i.bak '/ZSH History Manager/d' "$HOME/.zshenv" 2>/dev/null
sed -i.bak '/zsh_hist_mgr.sh/d' "$HOME/.zshenv" 2>/dev/null
rm -rf "$HOME/.zsh_hist_mgr"
echo "Uninstall complete. Please restart your shell."
EOUNINSTALL

chmod +x "$INSTALL_DIR/uninstall.sh"

echo "Installation complete!"
echo "Restart your shell or run: source ~/.zshenv"
echo ""
echo "To customize: edit SET_MY_HIST in $INSTALL_DIR/zsh_hist_mgr.sh"
echo "To uninstall: $INSTALL_DIR/uninstall.sh"
