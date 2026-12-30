#!/bin/bash
cd /root/opa-lab || exit 1
opa=/usr/local/bin/opa
name=test_archived_is_read_only

# 1. All tests pass with the learner's policy, and the new test exists.
$opa test policy/ -v > /tmp/opa-tests.txt 2>&1 || exit 1
grep -q "$name: PASS" /tmp/opa-tests.txt || exit 1

# 2. The new test fails with a policy that has no archived rule.
broken=$(mktemp -d)
trap 'rm -rf "$broken"' EXIT
cp policy/authz_test.rego policy/data.json "$broken/"
cat > "$broken/authz.rego" <<'REGO'
package app.authz

default allow := false

deny := set()

allow if {
    some role in data.user_roles[input.user]
    input.action in data.role_permissions[role]
}
REGO
$opa test "$broken" -v 2>&1 | grep -q "$name: FAIL"
