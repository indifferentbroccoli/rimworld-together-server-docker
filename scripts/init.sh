#!/bin/bash
source "/home/rimworld/server/functions.sh"

cat /branding

if [ ! -w "$SERVER_DIR" ]; then
  LogError "$SERVER_DIR is not writable by user $(id -u):$(id -g)"
  LogError "Give the folder you mounted to that user, e.g. sudo chown -R $(id -u):$(id -g) ./server-data"
  exit 1
fi

if [ ! -f "/rimworld/RTServer" ]; then
    LogWarn "rimworld server not found in server-files, forcing install regardless of UPDATE_ON_START"
    install
elif [ "${UPDATE_ON_START:-false}" = "true" ]; then
    install
else
    LogWarn "UPDATE_ON_START is set to false, skipping server update from Steam"
fi

update_server_info

trap term_handler SIGTERM SIGINT

start_server
wait "$server_pid"