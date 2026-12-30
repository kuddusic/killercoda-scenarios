#!/bin/bash
cd /root/opa-lab || exit 1
# Prints the decision for the given input.
ask() { echo "$1" | /usr/local/bin/opa eval --format raw -d policy/ -I "data.app.authz.${2:-allow}"; }

[ "$(ask '{"user":"alice","role":"admin","action":"update"}')" = true ] || exit 1
[ "$(ask '{"user":"bob","role":"viewer","action":"read"}')" = true ] || exit 1
[ "$(ask '{"user":"bob","role":"viewer","action":"delete","document":{"owner":"bob"}}')" = true ] || exit 1
[ "$(ask '{"user":"bob","role":"viewer","action":"delete","document":{"owner":"carla"}}')" = false ] || exit 1
[ "$(ask '{"user":"bob","role":"viewer","action":"update","document":{"owner":"bob"}}')" = false ] || exit 1
