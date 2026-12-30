
Alice is an admin and wants to delete a document. This is the **input**:

```
cd ~/opa-lab
cat > inputs/alice.json <<'JSON'
{"user": "alice", "role": "admin", "action": "delete"}
JSON
cat > inputs/bob.json <<'JSON'
{"user": "bob", "role": "viewer", "action": "delete"}
JSON
```{{exec}}

This is the **policy**:

```
cat > policy/authz.rego <<'REGO'
package app.authz

allow if input.role == "admin"
REGO
```{{exec}}

- `package app.authz` gives the policy a name. Its results appear under `data.app.authz`.
- `allow if ...` is a **rule**. `allow` is `true` if the condition holds.

Now ask for the decision about Alice:

```
opa eval --format pretty -d policy/ -i inputs/alice.json 'data.app.authz.allow'
```{{exec}}

You get `true`. Now ask about Bob:

```
opa eval --format pretty -d policy/ -i inputs/bob.json 'data.app.authz.allow'
```{{exec}}

You get `undefined`, not `false`. When no rule matches, Rego has no value to return. An application may not expect that, so a policy should always give a clear answer.

### Your task

Edit `~/opa-lab/policy/authz.rego` with `nano` or `vim`. Add this line below the package line, then ask about Bob again:

`default allow := false`

This makes the policy **deny by default**.

<details><summary>Solution</summary>

```
cat > ~/opa-lab/policy/authz.rego <<'REGO'
package app.authz

default allow := false

allow if input.role == "admin"
REGO
opa eval --format pretty -d policy/ -i inputs/bob.json 'data.app.authz.allow'
```{{exec}}

</details>
