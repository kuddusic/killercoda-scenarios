
Admins can do everything. Now viewers should be able to read. That takes two conditions, and both must be true:

```
cd ~/opa-lab
cat > policy/authz.rego <<'REGO'
package app.authz

default allow := false

allow if input.role == "admin"

allow if {
    input.role == "viewer"
    input.action == "read"
}
REGO
```{{exec}}

There are two things to remember:

- Lines **inside** one rule body are joined with **AND**.
- Several rules with the **same name** are joined with **OR**.

So `allow` is true if the user is an admin, **or** if they are a viewer **and** the action is `read`.

`opa eval` can also read input from the terminal with `-I`:

```
echo '{"user": "bob", "role": "viewer", "action": "read"}' | opa eval --format pretty -d policy/ -I 'data.app.authz.allow'
echo '{"user": "bob", "role": "viewer", "action": "delete"}' | opa eval --format pretty -d policy/ -I 'data.app.authz.allow'
```{{exec}}

You get `true`, then `false`.

### Your task

Requests can now include a document, such as `"document": {"owner": "bob"}`. Add a third `allow` rule so that **a document's owner can delete it**, whatever their role is. Owners get no other rights from this rule.

Try it with this request, which should give `true`:

```
echo '{"user": "bob", "role": "viewer", "action": "delete", "document": {"owner": "bob"}}' | opa eval --format pretty -d policy/ -I 'data.app.authz.allow'
```{{exec}}

<details><summary>Tip</summary>

You can compare two parts of the input with each other: `input.user == input.document.owner`

</details>

<details><summary>Solution</summary>

```
cat >> ~/opa-lab/policy/authz.rego <<'REGO'

allow if {
    input.action == "delete"
    input.user == input.document.owner
}
REGO
```{{exec}}

</details>
