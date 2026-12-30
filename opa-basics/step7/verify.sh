#!/bin/bash
cd /root/opa-lab || exit 1
curl -fs localhost:8181/health > /dev/null || exit 1
grep -Eq '"allow": ?false' answer.json || exit 1
grep -q 'archived documents are read-only, cannot delete' answer.json
