#!/bin/bash
cd /root/opa-lab || exit 1
# Prints the decision for the given input.
ask() { echo "$1" | /usr/local/bin/opa eval --format raw -d policy/ -I "data.app.authz.${2:-allow}"; }

grep -Eq 'dave|auditor' policy/authz.rego && exit 1
[ "$(ask '{"user":"dave","action":"read"}')" = true ] || exit 1
[ "$(ask '{"user":"dave","action":"export"}')" = true ] || exit 1
[ "$(ask '{"user":"dave","action":"update"}')" = false ] || exit 1
[ "$(ask '{"user":"dave","action":"delete"}')" = false ] || exit 1
[ "$(ask '{"user":"bob","action":"export"}')" = false ] || exit 1
[ "$(ask '{"user":"carla","action":"update"}')" = true ] || exit 1
