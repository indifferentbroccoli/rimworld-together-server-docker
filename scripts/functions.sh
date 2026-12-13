#!/bin/bash
CONSOLE_PIPE=/tmp/rtserver.stdin
CONFIG_DIR=/rimworld/Configs

LogInfo()    { printf '%s\n' "$1"; }
LogWarn()    { printf '\033[1;33m%s\033[0m\n' "$1"; }
LogError()   { printf '\033[1;31m%s\033[0m\n' "$1"; }
LogSuccess() { printf '\033[1;32m%s\033[0m\n' "$1"; }
LogAction()  { printf '\033[1;36m==== %s ====\033[0m\n' "$1"; }

get_latest() {
    RT_VERSION=$(curl -fsSI "https://github.com/RimWorld-Together/Rimworld-Together/releases/latest" \
        | grep -i '^location:' | sed 's#.*/tag/##' | tr -d '\r\n')

    LogInfo "Found latest version: ${RT_VERSION}."
}

configs_exist() {
    compgen -G "${CONFIG_DIR}/*.json" >/dev/null
}

first_boot() {
    configs_exist && return 0

    LogAction "First boot: generating default configs"

    (
        for _ in $(seq 1 60); do
            configs_exist && break
            sleep 1
        done
        sleep 5
        echo "quit"
    ) | (cd /rimworld && timeout 120 ./RTServer >/dev/null 2>&1)

    configs_exist || { LogError "First boot: no configs generated"; return 1; }
    LogSuccess "Default configs generated"
}

install() {
    LogAction "Starting server install"
    local version_file="/rimworld/.installed_version"
    RT_VERSION="${RT_VERSION:-latest}"

    if [ "$RT_VERSION" = "latest" ]; then
        get_latest || return 1
    fi

    if [ "$(cat "$version_file" 2>/dev/null)" = "$RT_VERSION" ]; then
        LogInfo "Server ${RT_VERSION} already installed, skipping download"
        return 0
    fi

    LogAction "Installing RimWorld Together server ${RT_VERSION}"

    curl -fSL -o /tmp/server.zip \
        "https://github.com/RimWorld-Together/Rimworld-Together/releases/download/${RT_VERSION}/Server-linux-x64.zip" \
        || { LogError "Download failed for ${RT_VERSION}"; return 1; }

    unzip -oq /tmp/server.zip -d /rimworld \
        || { LogError "Extract failed"; rm -f /tmp/server.zip; return 1; }

    rm -f /tmp/server.zip

    chmod +x /rimworld/RTServer
    echo "$RT_VERSION" > "$version_file"

    first_boot || exit 1

    LogSuccess "Server ${RT_VERSION} install complete"
}

set_setting() {
    local key="$1" value="$2"
    local settings="/rimworld/Configs/$3"
    local type="--arg"

    if jq -n --argjson v "$value" '$v' >/dev/null 2>&1; then
        type="--argjson"
    fi

    jq --arg key "$key" "$type" value "$value" \
        'setpath($key | split("."); $value)' "$settings" > "$settings.tmp" \
        && mv "$settings.tmp" "$settings"
}

update_server_info() {
    LogAction "Updating Configuration"
    set_setting Name "${SERVER_NAME:-Indifferent Broccoli Rimworld-Together Server}" ServerConfig.json
    set_setting Password "${SERVER_PASSWORD:-}" PasswordConfig.json
    set_setting MaxPlayers "${MAX_PLAYERS:-4}" ServerConfig.json
    set_setting EnableServerBrowser "${ENABLE_SERVER_BROWSER:-false}" ServerConfig.json
}

start_server() {
    rm -f "$CONSOLE_PIPE"
    mkfifo "$CONSOLE_PIPE"
    cd /rimworld

    LogAction "Starting Server"
    ./RTServer < "$CONSOLE_PIPE" &
    server_pid=$!

    exec 3>"$CONSOLE_PIPE"

    exec 4<&0
    cat <&4 >&3 &
}

term_handler() {
    LogAction "Shutting down server"
    echo "quit" >&3          # check the real command with `help`

    for _ in $(seq 1 30); do
        kill -0 "$server_pid" 2>/dev/null || break
        sleep 1
    done

    if kill -0 "$server_pid" 2>/dev/null; then
        LogWarn "Graceful shutdown timed out, sending SIGTERM"
        kill -TERM "$server_pid"
    fi

    wait "$server_pid" 2>/dev/null
    exec 3>&-
    exit 0
}