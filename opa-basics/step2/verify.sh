#!/bin/bash
cd /root/opa-lab || exit 1
# Prints the decision for the given input.
ask() { echo "$1" | /usr/local/bin/opa eval --format raw -d policy/ -I "data.app.authz.${2:-allow}"; }

[ "$(ask '{"user":"alice","role":"admin","action":"delete"}')" = true ] || exit 1
[ "$(ask '{"user":"bob","role":"viewer","action":"delete"}')" = false ] || exit 1
