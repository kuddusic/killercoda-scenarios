
So far the caller tells OPA which role the user has, and the policy names each role. It is better to keep those facts as **data**, so that you can add users and roles without editing the policy.

OPA loads JSON files next to your policy and makes them available under `data`:

```
cd ~/opa-lab
cat > policy/data.json <<'JSON'
{
  "user_roles": {
    "alice": ["admin"],
    "bob": ["viewer"],
    "carla": ["viewer", "editor"]
  },
  "role_permissions": {
    "admin": ["read", "update", "delete"],
    "editor": ["read", "update"],
    "viewer": ["read"]
  }
}
JSON
cat > policy/authz.rego <<'REGO'
package app.authz

default allow := false

allow if {
    some role in data.user_roles[input.user]
    input.action in data.role_permissions[role]
}

allow if {
    input.action == "delete"
    input.user == input.document.owner
}
REGO
```{{exec}}

- `some role in ...` tries each of the user's roles. One match is enough, so you don't write a loop.
- `input.action in ...` checks whether a list contains a value.

Carla has two roles, and the `editor` role allows updates:

```
echo '{"user": "carla", "action": "update"}' | opa eval --format pretty -d policy/ -I 'data.app.authz.allow'
```{{exec}}

### Your task

Dave joins as an `auditor`. Auditors can `read` documents and `export` them, and nothing else. Make this work by editing **only** `~/opa-lab/policy/data.json`.

<details><summary>Tip</summary>

Add one entry to `user_roles` and one to `role_permissions`. JSON needs a comma between entries, but not after the last one.

</details>

<details><summary>Solution</summary>

```
cat > ~/opa-lab/policy/data.json <<'JSON'
{
  "user_roles": {
    "alice": ["admin"],
    "bob": ["viewer"],
    "carla": ["viewer", "editor"],
    "dave": ["auditor"]
  },
  "role_permissions": {
    "admin": ["read", "update", "delete"],
    "editor": ["read", "update"],
    "viewer": ["read"],
    "auditor": ["read", "export"]
  }
}
JSON
echo '{"user": "dave", "action": "export"}' | opa eval --format pretty -d policy/ -I 'data.app.authz.allow'
```{{exec}}

</details>
