#!/bin/bash
# install.sh - Installer for ZSH History Manager
# One-liner: curl -fsSL https://raw.githubusercontent.com/iameswan/zsh_hist_mgr/main/install.sh | bash

INSTALL_DIR="$HOME/.zsh_hist_mgr"
ZSHENV="$HOME/.zshenv"
REPO_BASE="https://raw.githubusercontent.com/iameswan/zsh_hist_mgr/main"

echo "Installing ZSH History Manager..."

mkdir -p "$INSTALL_DIR"

curl -fsSL "${REPO_BASE}/zsh_hist_mgr.sh" -o "$INSTALL_DIR/zsh_hist_mgr.sh"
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
