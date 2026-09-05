#!/bin/bash
t=$(osascript -e 'tell application "Spotify" to if player state is playing then (name of current track) & " – " & (artist of current track)' 2>/dev/null)
[ -z "$t" ] && echo '—' || echo "$t" | cut -c1-40
