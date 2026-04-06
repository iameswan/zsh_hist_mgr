# zsh_hist_mgr

A ZSH history manager that extends beyond the default `~/.zsh_history` limit. Adds an extended search (similar to Ctrl+R) bound to **Ctrl+E**, logs commands with timestamps and working directory to rotating log files, and uses **fzf** for interactive search over current session + archived logs.

---

## Requirements

- **ZSH** — your default shell
- **fzf** — fuzzy finder for interactive search (auto-install attempted on first load)

---

## Installation

### Option 1: One-command install (recommended)

```bash
curl -fsSL https://cdn.jsdelivr.net/gh/iameswan/zsh_hist_mgr@main/install.sh | bash
```

The installer loads `zsh_hist_mgr.sh` from the same CDN first; if that fails, it falls back to `raw.githubusercontent.com`. Some networks block the `*.githubusercontent.com` host used by `raw.githubusercontent.com` and `raw.github.com` (they redirect there)—the jsDelivr URL avoids that.

Alternate one-liner (GitHub raw, when your DNS allows it):

```bash
curl -fsSL https://raw.githubusercontent.com/iameswan/zsh_hist_mgr/main/install.sh | bash
```

Then restart your shell or run `source ~/.zshenv`.

### Option 2: Manual install

```bash
# Create install directory
mkdir -p ~/.zsh_hist_mgr

# Clone or download the repo, then copy the script
cp /path/to/zsh_hist_mgr/zsh_hist_mgr.sh ~/.zsh_hist_mgr/

# Add to your shell config (~/.zshenv or ~/.zshrc)
echo '[[ -f ~/.zsh_hist_mgr/zsh_hist_mgr.sh ]] && source ~/.zsh_hist_mgr/zsh_hist_mgr.sh' >> ~/.zshenv

# Reload
source ~/.zshenv
```

### Uninstall

```bash
~/.zsh_hist_mgr/uninstall.sh
```

Or manually: remove the source line from `~/.zshenv`, then `rm -rf ~/.zsh_hist_mgr`.

---

## Usage

### Key binding

| Key | Action |
|-----|--------|
| **Ctrl+E** | Extended history search — fzf over current session + all archived logs |

### In fzf

- **Ctrl+R** — Toggle sort order
- **ENTER** — Execute selected command
- **ESC** — Cancel

### Shell functions

| Function | Usage | Description |
|----------|-------|--------------|
| `search_extended_history <term>` | `search_extended_history "grep"` | Grep all history logs for term |
| `list_history_logs` | `list_history_logs` | List history log files |
| `cleanup_history_logs [days]` | `cleanup_history_logs 30` | Delete logs older than N days (default: 30) |
| `grephist <term> [-c N]` | `grephist "docker" -c 3` | Grep history with optional context lines |
| `show_history_settings` | `show_history_settings` | Show current history config |

---

## Configuration

Set these variables **before** sourcing the script, or edit `~/.zsh_hist_mgr/zsh_hist_mgr.sh` after install:

| Variable | Default | Description |
|----------|---------|-------------|
| `SET_MY_HIST` | `50000` | Max history size in memory |
| `EXTENDED_HISTORY_DIR` | `~/.logs/zsh` | Directory for history logs |
| `EXTENDED_HISTORY_ROTATION_THRESHOLD` | `0.9` | Rotate when history reaches 90% of `SET_MY_HIST` |
| `EXTENDED_HISTORY_DATE_FORMAT` | `+%Y-%m-%d.%H:%M:%S` | Timestamp format in logs |
| `EXTENDED_HISTORY_FILE_DATE_FORMAT` | `+%Y-%m-%d` | Date format in log filenames |

Example (add to `~/.zshenv` before the source line):

```zsh
export SET_MY_HIST=100000
[[ -f ~/.zsh_hist_mgr/zsh_hist_mgr.sh ]] && source ~/.zsh_hist_mgr/zsh_hist_mgr.sh
```

---

## Output & Log Locations

| Location | Description |
|----------|-------------|
| `~/.zsh_history` | Standard ZSH history (in-memory + on exit) |
| `~/.logs/zsh/` | Extended history logs (timestamped, rotating) |

### Log format

- **Filename:** `zsh_history-YYYY-MM-DD-{limit}-{NNN}.log`
- **Line format:** `{timestamp} {cwd} $ {command}`

Example:

```
2025-03-20.14:32:01 /home/user/projects $ git status
```

### Rotation

A new log file is created when history reaches 90% of `SET_MY_HIST` (configurable via `EXTENDED_HISTORY_ROTATION_THRESHOLD`).

---

## convert_times.sh (optional utility)

Converts ZSH history timestamps from Unix epoch to human-readable format.

```bash
./convert_times.sh
```

- **Input:** `~/.zsh_history`
- **Output:** `~/.converted_history`

**Platform note:** Uses `date -r` (BSD/macOS). On Linux/GNU, you would need to change `date -r $timestamp` to `date -d @$timestamp`.

---

## Caveats

1. **Root user** — Logging is skipped when running as root.
2. **macOS session history** — Disables `~/.zsh_sessions` and creates `~/.zsh_sessions_disable` to avoid conflicts.
3. **History logs contain commands** — May include sensitive data (passwords, secrets). Protect the log directory:
   ```bash
   chmod 700 ~/.logs/zsh
   ```
4. **fzf auto-install** — On first load, the script attempts to install fzf via Homebrew (macOS), apt (Debian/Ubuntu), or yum (RHEL/CentOS). If that fails, install fzf manually: https://github.com/junegunn/fzf

---

## License

MIT — see [LICENSE](LICENSE).
