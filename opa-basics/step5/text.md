
A plain `false` doesn't tell anyone what went wrong. Rules can also build a **set** of values, such as a list of reasons:

```
cd ~/opa-lab
cat > policy/authz.rego <<'REGO'
package app.authz

default allow := false

allow if {
    count(deny) == 0
    some role in data.user_roles[input.user]
    input.action in data.role_permissions[role]
}

allow if {
    count(deny) == 0
    input.action == "delete"
    input.user == input.document.owner
}

deny contains msg if {
    input.document.archived
    input.action != "read"
    msg := sprintf("archived documents are read-only, cannot %s", [input.action])
}
REGO
```{{exec}}

- `deny contains msg if ...` adds `msg` to the set `deny` each time the body is true.
- `:=` assigns a value to a variable.
- `count(deny) == 0` means that any reason to deny overrides both `allow` rules.

Alice is an admin, but the document is archived. Ask for the whole package to see both results:

```
echo '{"user": "alice", "action": "update", "document": {"archived": true}}' | opa eval --format pretty -d policy/ -I 'data.app.authz'
```{{exec}}

### Your task

Add a second `deny` rule. When the request has no `user`, it should add exactly this message:

`user is required`

Test it with a request that has no user:

```
echo '{"action": "read"}' | opa eval --format pretty -d policy/ -I 'data.app.authz'
```{{exec}}

<details><summary>Tip</summary>

A missing field is undefined, and `not` turns undefined into true: `not input.user`

</details>

<details><summary>Solution</summary>

```
cat >> ~/opa-lab/policy/authz.rego <<'REGO'

deny contains "user is required" if not input.user
REGO
```{{exec}}

</details>
