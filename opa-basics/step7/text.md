
Applications usually run OPA as a server and ask it questions over HTTP. Start it in the background with your policy and data:

```
cd ~/opa-lab
opa run --server --addr localhost:8181 policy/ > opa.log 2>&1 &
sleep 2; curl -s localhost:8181/health
```{{exec}}

An empty `{}` means that OPA is healthy.

The URL follows the package name, so `data.app.authz.allow` becomes `/v1/data/app/authz/allow`. The request body wraps your input in an `input` field:

```
curl -s localhost:8181/v1/data/app/authz/allow -d '{"input": {"user": "bob", "action": "read"}}'
```{{exec}}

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
```{{exec}}

</details>
