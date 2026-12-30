#!/bin/bash
[ -x /usr/local/bin/opa ] && /usr/local/bin/opa version | grep -q '^Rego Version: v1'
