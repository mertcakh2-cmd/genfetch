#!/usr/bin/env bash

GEN_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/genfetch"
GEN_CONFIG="$GEN_DIR/config"

gen_init() {
    mkdir -p "$GEN_DIR"
    chmod 700 "$GEN_DIR"
    touch "$GEN_CONFIG"
    chmod 600 "$GEN_CONFIG"
}

gen_get() {
    local key="$1"
    grep -m1 "^${key}=" "$GEN_CONFIG" 2>/dev/null |
        cut -d= -f2-
}

gen_set() {
    local key="$1"
    local value="$2"
    local tmp

    gen_init
    tmp=$(mktemp "$GEN_DIR/config.XXXXXX")

    grep -v "^${key}=" "$GEN_CONFIG" > "$tmp" || true
    printf '%s=%s\n' "$key" "$value" >> "$tmp"

    chmod 600 "$tmp"
    mv "$tmp" "$GEN_CONFIG"
}

gen_color() {
    local hex
    hex=$(gen_get COLOR)
    hex="${hex#\#}"

    [[ "$hex" =~ ^[[:xdigit:]]{6}$ ]] || hex="00D7FF"

    printf '\033[38;2;%d;%d;%dm' \
        "$((16#${hex:0:2}))" \
        "$((16#${hex:2:2}))" \
        "$((16#${hex:4:2}))"
}

gen_reset=$'\033[0m'
