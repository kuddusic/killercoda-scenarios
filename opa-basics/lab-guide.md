# OPA basics: write your first policies

Run these commands as root on a Linux amd64 machine. A Killercoda Ubuntu playground works, but it has no CHECK button for this lab.

Most applications have rules such as "only admins can delete documents". When those rules are scattered through application code, they are hard to find, change and test.

**Open Policy Agent (OPA)** moves them into one place. Your application asks OPA a question, and OPA answers it:

1. The application sends **input**, which is JSON that describes the request.
2. OPA evaluates your **policy**, along with any **data** you have loaded.
3. OPA returns a **decision**, which is also JSON.

OPA only decides. Your application still has to enforce the answer, for example by returning a 403.

Policies are written in a language called **Rego** (pronounced "ray-go").

In this scenario you build the access policy for a small document app. Each step has a short explanation, commands to run, and a task of your own. You need basic Linux command line skills, and no OPA experience.

## Step 1: Install OPA

OPA is a single binary. Download version 1.23.3 and its checksum:

```
mkdir -p ~/opa-lab/policy ~/opa-lab/inputs && cd ~/opa-lab
BASE=https://github.com/open-policy-agent/opa/releases/download/v1.23.3
curl -fsSLO $BASE/opa_linux_amd64_static
curl -fsSLO $BASE/opa_linux_amd64_static.sha256
```

Check that the download is intact. You should see `OK`:

```
sha256sum -c opa_linux_amd64_static.sha256
```

### Your task

Install the file as `/usr/local/bin/opa` and make it executable, so that `opa version` works from any directory.

<details><summary>Solution</summary>

```
install -m 755 ~/opa-lab/opa_linux_amd64_static /usr/local/bin/opa
rm ~/opa-lab/opa_linux_amd64_static*
opa version
```

</details>

In the output, `Rego Version: v1` is the current syntax. Many older tutorials use v0, where rules are written without the `if` and `contains` keywords. Those examples need changes to run here.

## Step 2: Make your first decision

Alice is an admin and wants to delete a document. This is the **input**:

```
cd ~/opa-lab
cat > inputs/alice.json <<'JSON'
{"user": "alice", "role": "admin", "action": "delete"}
JSON
cat > inputs/bob.json <<'JSON'
{"user": "bob", "role": "viewer", "action": "delete"}
JSON
```

This is the **policy**:

```
cat > policy/authz.rego <<'REGO'
package app.authz

allow if input.role == "admin"
REGO
```

- `package app.authz` gives the policy a name. Its results appear under `data.app.authz`.
- `allow if ...` is a **rule**. `allow` is `true` if the condition holds.

Now ask for the decision about Alice:

```
opa eval --format pretty -d policy/ -i inputs/alice.json 'data.app.authz.allow'
```

You get `true`. Now ask about Bob:

```
opa eval --format pretty -d policy/ -i inputs/bob.json 'data.app.authz.allow'
```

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
```

</details>

## Step 3: Combine rules with AND and OR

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
```

There are two things to remember:

- Lines **inside** one rule body are joined with **AND**.
- Several rules with the **same name** are joined with **OR**.

So `allow` is true if the user is an admin, **or** if they are a viewer **and** the action is `read`.

`opa eval` can also read input from the terminal with `-I`:

```
echo '{"user": "bob", "role": "viewer", "action": "read"}' | opa eval --format pretty -d policy/ -I 'data.app.authz.allow'
echo '{"user": "bob", "role": "viewer", "action": "delete"}' | opa eval --format pretty -d policy/ -I 'data.app.authz.allow'
```

You get `true`, then `false`.

### Your task

Requests can now include a document, such as `"document": {"owner": "bob"}`. Add a third `allow` rule so that **a document's owner can delete it**, whatever their role is. Owners get no other rights from this rule.

Try it with this request, which should give `true`:

```
echo '{"user": "bob", "role": "viewer", "action": "delete", "document": {"owner": "bob"}}' | opa eval --format pretty -d policy/ -I 'data.app.authz.allow'
```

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
```

</details>

## Step 4: Separate policy from data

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
```

- `some role in ...` tries each of the user's roles. One match is enough, so you don't write a loop.
- `input.action in ...` checks whether a list contains a value.

Carla has two roles, and the `editor` role allows updates:

```
echo '{"user": "carla", "action": "update"}' | opa eval --format pretty -d policy/ -I 'data.app.authz.allow'
```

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
```

</details>

## Step 5: Explain a denial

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
```

- `deny contains msg if ...` adds `msg` to the set `deny` each time the body is true.
- `:=` assigns a value to a variable.
- `count(deny) == 0` means that any reason to deny overrides both `allow` rules.

Alice is an admin, but the document is archived. Ask for the whole package to see both results:

```
echo '{"user": "alice", "action": "update", "document": {"archived": true}}' | opa eval --format pretty -d policy/ -I 'data.app.authz'
```

### Your task

Add a second `deny` rule. When the request has no `user`, it should add exactly this message:

`user is required`

Test it with a request that has no user:

```
echo '{"action": "read"}' | opa eval --format pretty -d policy/ -I 'data.app.authz'
```

<details><summary>Tip</summary>

A missing field is undefined, and `not` turns undefined into true: `not input.user`

</details>

<details><summary>Solution</summary>

```
cat >> ~/opa-lab/policy/authz.rego <<'REGO'

deny contains "user is required" if not input.user
REGO
```

</details>

## Step 6: Test your policy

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
```

You should see `PASS: 3/3`.

### Your task

Nothing tests the archived document rule yet, so someone could delete it by accident. Add a test named `test_archived_is_read_only` which proves that **Alice cannot update an archived document**.

Your tests must pass with your policy. Then remove the archived rule for a moment and run them again: your new test must fail.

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
```

</details>

## Step 7: Ask OPA over HTTP

Applications usually run OPA as a server and ask it questions over HTTP. Start it in the background with your policy and data:

```
cd ~/opa-lab
opa run --server --addr localhost:8181 policy/ > opa.log 2>&1 &
sleep 2; curl -s localhost:8181/health
```

An empty `{}` means that OPA is healthy.

The URL follows the package name, so `data.app.authz.allow` becomes `/v1/data/app/authz/allow`. The request body wraps your input in an `input` field:

```
curl -s localhost:8181/v1/data/app/authz/allow -d '{"input": {"user": "bob", "action": "read"}}'
```

The answer is `{"result":true}`. This is all an application has to do: send the request, read `result`, and enforce it.

### Your task

Alice tries to `delete` an archived document. Ask the server for the **whole** `app.authz` package, so that you get `allow` and `deny` together, and save the response as `~/opa-lab/answer.json`.

<details><summary>Tip</summary>

Leave `/allow` off the URL, and use `curl -o answer.json` to save the response.

</details>

<details><summary>Solution</summary>

```
curl -s localhost:8181/v1/data/app/authz -o ~/opa-lab/answer.json -d '{"input": {"user": "alice", "action": "delete", "document": {"archived": true}}}'
cat ~/opa-lab/answer.json
```

</details>

## Finish

You built, tested and served a complete access policy. You now know how to:

- Write rules in Rego, and deny by default
- Combine conditions with AND and OR
- Keep facts in `data`, separate from the policy
- Return reasons with `deny contains msg`
- Test policies with `opa test`
- Get decisions from the command line and over HTTP

### Where to go next

- [Rego policy language](https://www.openpolicyagent.org/docs/policy-language)
- [Rego Playground](https://play.openpolicyagent.org), to try policies in your browser
- [OPA for Kubernetes](https://www.openpolicyagent.org/docs/kubernetes), to control what can be created in a cluster

In production, also secure the OPA server itself. This lab only listened on `localhost`, without authentication. See [OPA security](https://www.openpolicyagent.org/docs/security).
