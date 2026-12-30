
Policies are code, so you can test them. A test is a rule whose name starts with `test_`. The `with` keyword replaces `input` or `data` for one expression:

```
cd ~/opa-lab
cat > policy/authz_test.rego <<'REGO'
package app.authz_test

import data.app.authz

test_viewer_can_read if {
    authz.allow with input as {"user": "bob", "action": "read"}
}

test_viewer_cannot_update if {
    not authz.allow with input as {"user": "bob", "action": "update"}
}

test_unknown_user_is_denied if {
    not authz.allow with input as {"user": "mallory", "action": "read"}
}
REGO
opa test policy/ -v
```{{exec}}

You should see `PASS: 3/3`.

### Your task

Nothing tests the archived document rule yet, so someone could delete it by accident. Add a test named `test_archived_is_read_only` which proves that **Alice cannot update an archived document**.

CHECK runs your tests twice. They must pass with your policy, and your new test must fail when the archived rule is removed.

<details><summary>Tip</summary>

Alice is an admin, so the archived rule is the only thing that stops the update. The input needs `"document": {"archived": true}`.

</details>

<details><summary>Solution</summary>

```
cat >> ~/opa-lab/policy/authz_test.rego <<'REGO'

test_archived_is_read_only if {
    not authz.allow with input as {
        "user": "alice",
        "action": "update",
        "document": {"archived": true},
    }
}
REGO
opa test policy/ -v
```{{exec}}

</details>
