# Primary History Size Configuration
# Change this value to adjust all history limits
SET_MY_HIST=50000

# Disable macOS session-based history
export SHELL_SESSIONS_DISABLE=1

# Remove existing sessions directory and create disable file if they exist
if [[ -d "$HOME/.zsh_sessions" ]]; then
    rm -rf "$HOME/.zsh_sessions"
    touch "$HOME/.zsh_sessions_disable"
fi

# ZSH Extended History Configuration
# Configurable variables for history management
EXTENDED_HISTORY_DIR="${HOME}/.logs/zsh"              # Base directory for history logs
EXTENDED_HISTORY_ROTATION_THRESHOLD=0.9               # Rotate at 90% of SET_MY_HIST
EXTENDED_HISTORY_DATE_FORMAT="+%Y-%m-%d.%H:%M:%S"    # Timestamp format for logs
EXTENDED_HISTORY_FILE_DATE_FORMAT="+%Y-%m-%d"        # Date format for filenames

# Configure base history settings using SET_MY_HIST
HISTFILE="${HOME}/.zsh_history"
HISTSIZE=$SET_MY_HIST
SAVEHIST=$SET_MY_HIST

# History options
setopt EXTENDED_HISTORY       # Save timestamp and duration
setopt SHARE_HISTORY         # Share history between sessions
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_VERIFY
setopt INC_APPEND_HISTORY    # Immediately append to history file

# Create history directory if it doesn't exist
[[ ! -d "$EXTENDED_HISTORY_DIR" ]] && mkdir -p "$EXTENDED_HISTORY_DIR"

# Function to generate history log filename based on current limits and count
_generate_history_logname() {
    # Ensure integer values
    local hist_limit=${SET_MY_HIST:=50000}
    local date_stamp=$(date "$EXTENDED_HISTORY_FILE_DATE_FORMAT")
    local log_pattern="${EXTENDED_HISTORY_DIR}/zsh_history-${date_stamp}-${hist_limit}-*.log"
    # Clean up the count number
    local log_count=$(ls ${log_pattern} 2>/dev/null | wc -l | tr -d ' ')
    log_count=$(( log_count + 1 ))
    echo "zsh_history-${date_stamp}-${hist_limit}-$(printf "%03d" ${log_count}).log"
}

# Function to get current history count
_get_history_count() {
    fc -l 1 | wc -l
}

# Enhanced preexec hook with limit awareness
preexec() {
    if [ "$(id -u)" -ne 0 ]; then
        # Convert current_count to integer explicitly
        local current_count=$(fc -l 1 | wc -l | tr -d ' ')
        # Calculate threshold without decimal points
        local rotation_threshold=$(( SET_MY_HIST * 9 / 10 ))
        
        local cmd_timestamp=$(date "$EXTENDED_HISTORY_DATE_FORMAT")
        local current_dir=$(pwd)
        local cmd="$3"
        
        # Use (( )) for integer comparison instead of [ ]
        if (( current_count >= rotation_threshold )); then
            local logfile=$(_generate_history_logname)
            echo "${cmd_timestamp} ${current_dir} $ ${cmd}" >> "${EXTENDED_HISTORY_DIR}/${logfile}"
        else
            local current_logfile="zsh_history-$(date "$EXTENDED_HISTORY_FILE_DATE_FORMAT").log"
            echo "${cmd_timestamp} ${current_dir} $ ${cmd}" >> "${EXTENDED_HISTORY_DIR}/${current_logfile}"
        fi
    fi
}

# Utility function to search through all history logs
search_extended_history() {
    if [ $# -eq 0 ]; then
        echo "Usage: search_extended_history <search_term>"
        return 1
    fi
    find "$EXTENDED_HISTORY_DIR" -type f -name "zsh_history-*.log" -exec grep -H "$1" {} \;
}

# Utility function to list all history log files
list_history_logs() {
    ls -lah "$EXTENDED_HISTORY_DIR" | grep "zsh_history-"
}

# Utility function to cleanup old history logs
cleanup_history_logs() {
    local days=${1:-30}  # Default to 30 days
    find "$EXTENDED_HISTORY_DIR" -type f -name "zsh_history-*.log" -mtime +$days -delete
}

# Enhanced grep through all history files with context
grephist() {
    if [ $# -eq 0 ]; then
        echo "Usage: grephist <search_term> [-c <context_lines>]"
        return 1
    fi
    
    local search_term="$1"
    local context=0
    
    if [[ "$2" == "-c" && -n "$3" ]]; then
        context="$3"
    fi
    
    # Create temporary file for search results
    local temp_file=$(mktemp)
    
    {
        # Search current session history
        fc -l 1 | grep -i "$search_term"
        
        # Search through log files
        find "$EXTENDED_HISTORY_DIR" -type f -name "zsh_history-*.log" | \
        while read -r file; do
            grep -i "$search_term" "$file"
        done
    } | sed -E 's/^[[:space:]]*[0-9]*[[:space:]]*//g' | awk '!seen[$0]++' > "$temp_file"
    
    # Use fzf to display results
    local selected_cmd=$(cat "$temp_file" | \
        fzf --tac \
            --no-sort \
            --exact \
            --cycle \
            --height 50% \
            --layout=reverse \
            --preview "echo {} | grep -A $context -B $context '.' | grep -C $context '.' || echo {}" \
            --preview-window=up:3:wrap \
            --bind 'ctrl-r:toggle-sort' \
            --header "Search results for: $search_term (CTRL-R: toggle sort, ENTER: execute, ESC: cancel)")
    
    # Clean up temp file
    rm "$temp_file"
    
    # If a command was selected, put it on the command line
    if [ -n "$selected_cmd" ]; then
        print -z "$(echo "$selected_cmd" | sed -E 's/^[0-9]{4}-[0-9]{2}-[0-9]{2}\.[0-9]{2}:[0-9]{2}:[0-9]{2} .*\$ //')"
    fi
}

# Create the ZLE widget
zle -N enhanced_history_search

# Bind Ctrl+E for enhanced search
bindkey '^E' enhanced_history_search

# Update the fzf header to reflect the new key binding
function enhanced_history_search() {
    local selected_cmd
    
    # Create a temporary file to store combined history
    local temp_file=$(mktemp)
    
    # Combine current history and logged history
    {
        # Current session history
        fc -l 1 | sed 's/^[[:space:]]*[0-9]*[[:space:]]*//'
        
        # Logged history from files - clean timestamps and paths
        find "$EXTENDED_HISTORY_DIR" -type f -name "zsh_history-*.log" -exec cat {} \; | \
            sed -E 's/^[0-9]{4}-[0-9]{2}-[0-9]{2}\.[0-9]{2}:[0-9]{2}:[0-9]{2} .*\$ //'
    } | awk '!seen[$0]++' > "$temp_file"
    
    # Use fzf for interactive search
    selected_cmd=$(cat "$temp_file" | \
        fzf --tac \
            --no-sort \
            --exact \
            --cycle \
            --height 50% \
            --layout=reverse \
            --preview 'echo {}' \
            --preview-window=up:3:wrap \
            --bind 'ctrl-r:toggle-sort' \
            --header 'Press CTRL-R to toggle sort, ENTER to execute, ESC to cancel')
    
    # Clean up temp file
    rm "$temp_file"
    
    # If a command was selected, put it on the command line
    if [ -n "$selected_cmd" ]; then
        BUFFER="$selected_cmd"
        CURSOR=$#BUFFER
        zle redisplay
    fi
}


# Function to install required dependencies
setup_history_search() {
    # Check if fzf is already installed
    if command -v fzf >/dev/null 2>&1; then
        return 0
    fi

    # Check if we've already attempted installation
    if [[ -f "${EXTENDED_HISTORY_DIR}/.fzf_installed" ]]; then
        return 0
    fi

    local install_success=false
    
    if [[ "$(uname)" == "Darwin" ]]; then
        if command -v brew >/dev/null 2>&1; then
            echo "Installing fzf for enhanced search capabilities..."
            brew install fzf && install_success=true
        fi
    elif command -v apt-get >/dev/null 2>&1; then
        echo "Installing fzf for enhanced search capabilities..."
        sudo apt-get install -y fzf && install_success=true
    elif command -v yum >/dev/null 2>&1; then
        echo "Installing fzf for enhanced search capabilities..."
        sudo yum install -y fzf && install_success=true
    else
        echo "Please install fzf manually: https://github.com/junegunn/fzf"
        touch "${EXTENDED_HISTORY_DIR}/.fzf_installed"
        return 1
    fi
    
    if $install_success; then
        touch "${EXTENDED_HISTORY_DIR}/.fzf_installed"
        echo "fzf installation completed successfully"
        return 0
    else
        echo "fzf installation failed"
        touch "${EXTENDED_HISTORY_DIR}/.fzf_installed"
        return 1
    fi
}

# Run setup on first load
setup_history_search

# Optional: Function to display current history settings
show_history_settings() {
    echo "Current History Configuration:"
    echo "History Size Limit: $SET_MY_HIST"
    echo "History File: $HISTFILE"
    echo "Extended History Directory: $EXTENDED_HISTORY_DIR"
    echo "Rotation Threshold: ${EXTENDED_HISTORY_ROTATION_THRESHOLD}% of $SET_MY_HIST"
    echo "Current History Count: $(_get_history_count)"
}
