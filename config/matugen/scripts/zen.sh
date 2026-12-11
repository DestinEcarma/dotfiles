#!/usr/bin/env bash

# This copies matugen's CSS into the default Zen profile.

# Caviats; requires closing zen to apply changes
# Can't fully trust zen-wabi

set -euo pipefail

src="$HOME/.config/matugen/generated/zen.css"
found=0

for root in "$HOME/.zen" "$HOME/.config/zen" "$HOME/.var/app/app.zen_browser.zen/.zen"; do
    ini="$root/profiles.ini"
    [[ -f $ini ]] || continue

    path=$(awk '/^\[/{s=/^\[Install/} s && /^Default=/{print substr($0,9); exit}' "$ini")

    if [[ -z $path ]]; then
        path=$(awk '/^\[/{if(d){exit} p=""} /^Path=/{p=substr($0,6)} /^Default=1/{d=1} END{if(d)print p}' "$ini")
    fi

    [[ -n $path ]] || continue
    [[ $path = /* ]] || path="$root/$path"
    [[ -d $path ]] || continue

    mkdir -p "$path/chrome"
    cp "$src" "$path/chrome/matugen.css"

    css="$path/chrome/userChrome.css"
    touch "$css"
    if ! grep -q 'matugen.css' "$css"; then
        new=$(
            printf '@import "matugen.css";\n'
            cat "$css"
        )
        printf '%s\n' "$new" >"$css"
    fi

    pref='user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);'
    grep -qF "$pref" "$path/user.js" 2>/dev/null || printf '\n%s\n' "$pref" >>"$path/user.js"

    echo "Themed: $path"
    found=1
done

((found)) || {
    echo "No default Zen profile found" >&2; exit 1
}
