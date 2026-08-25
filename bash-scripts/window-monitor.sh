#!/bin/bash

# Print static header (these lines stay fixed)
echo "Starting active window monitor (Ctrl+C to stop)..."
echo "This will help identify the exact window class names for profile switching"
echo ""

# Save cursor position after the header lines (row 3, column 0)
tput sc

# Function to get monitor index for a point (x,y)
get_monitor_geometry() {
    local px=$1
    local py=$2
    local monitors=$(xrandr --listmonitors | tail -n +2)
    while IFS= read -r line; do
        if [[ $line =~ ^[[:space:]]*([0-9]+):[[:space:]]+[^[:space:]]+[[:space:]]+([0-9]+)/([0-9]+)x([0-9]+)/([0-9]+)\+([0-9]+)\+([0-9]+) ]]; then
            local idx=${BASH_REMATCH[1]}
            local w=${BASH_REMATCH[2]}
            local h=${BASH_REMATCH[4]}
            local offx=${BASH_REMATCH[6]}
            local offy=${BASH_REMATCH[7]}
            if (( px >= offx && px < offx + w && py >= offy && py < offy + h )); then
                echo "$idx"
                return 0
            fi
        fi
    done <<< "$monitors"
    echo "unknown"
    return 1
}

while true; do
    # Restore cursor to saved position (after static header)
    tput rc

    # Clear the entire line we're about to write (for each line we'll do tput el)
    # We'll print each line with a leading tput el to clear remnants.

    # Get active window ID
    WINDOW_ID=$(xdotool getactivewindow 2>/dev/null)

    # Get mouse coordinates (absolute) – use distinct names
    eval "$(xdotool getmouselocation --shell 2>/dev/null)"
    MOUSE_X=${X:-?}
    MOUSE_Y=${Y:-?}

    TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

    # Print timestamp (always present)
    tput el
    echo "Timestamp: $TIMESTAMP"

    if [[ -n "$WINDOW_ID" && "$WINDOW_ID" != "0" ]]; then
        # Window class and title
        WINDOW_CLASS=$(xdotool getwindowclassname "$WINDOW_ID" 2>/dev/null)
        WINDOW_TITLE=$(xdotool getwindowname "$WINDOW_ID" 2>/dev/null)

        # Get window geometry using distinct names
        eval "$(xdotool getwindowgeometry --shell "$WINDOW_ID" 2>/dev/null)"
        WIN_X=${X:-0}
        WIN_Y=${Y:-0}
        WIN_W=${WIDTH:-0}
        WIN_H=${HEIGHT:-0}

        # Determine monitor containing window centre
        if (( WIN_W > 0 && WIN_H > 0 )); then
            CENTRE_X=$((WIN_X + WIN_W / 2))
            CENTRE_Y=$((WIN_Y + WIN_H / 2))
            MONITOR_INDEX=$(get_monitor_geometry "$CENTRE_X" "$CENTRE_Y")
        else
            MONITOR_INDEX="unknown"
        fi

        # Relative mouse coordinates
        if [[ "$MOUSE_X" != "?" && "$MOUSE_Y" != "?" ]]; then
            REL_X=$((MOUSE_X - WIN_X))
            REL_Y=$((MOUSE_Y - WIN_Y))
            if (( REL_X >= 0 && REL_X < WIN_W && REL_Y >= 0 && REL_Y < WIN_H )); then
                MOUSE_REL="($REL_X, $REL_Y)"
            else
                MOUSE_REL="(outside window)"
            fi
        else
            MOUSE_REL="(unavailable)"
        fi

        # Print window information – each line cleared first
        tput el
        echo "Active Window:"
        tput el
        echo "  Class: $WINDOW_CLASS"
        tput el
        echo "  Title: $WINDOW_TITLE"
        tput el
        echo "  Size: ${WIN_W}x${WIN_H}"
        tput el
        echo "  Position: (${WIN_X}, ${WIN_Y})"
        tput el
        echo "  Monitor: $MONITOR_INDEX"
        tput el
        echo "  Mouse Absolute: ($MOUSE_X, $MOUSE_Y)"
        tput el
        echo "  Mouse Relative (to window): $MOUSE_REL"
    else
        tput el
        echo "No active window detected"
        tput el
        echo "  Mouse Absolute: ($MOUSE_X, $MOUSE_Y)"
        # Clear remaining lines that would have shown window info
        for i in {1..8}; do
            tput el
            echo
        done
    fi

    # Separator line
    tput el
    echo "----------------------------------------"

    # Move cursor back up to the saved position for next iteration
    # We printed exactly 10 lines (timestamp + 8 window lines + separator)
    # So we move up 10 lines.
    tput cuu 10

    sleep 1
done
