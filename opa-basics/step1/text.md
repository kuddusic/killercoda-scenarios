
OPA is a single binary. Download version 1.23.3 and its checksum:

```
mkdir -p ~/opa-lab/policy ~/opa-lab/inputs && cd ~/opa-lab
BASE=https://github.com/open-policy-agent/opa/releases/download/v1.23.3
curl -fsSLO $BASE/opa_linux_amd64_static
curl -fsSLO $BASE/opa_linux_amd64_static.sha256
```{{exec}}

Check that the download is intact. You should see `OK`:

```
sha256sum -c opa_linux_amd64_static.sha256
```{{exec}}

### Your task

Install the file as `/usr/local/bin/opa` and make it executable, so that `opa version` works from any directory.

<details><summary>Solution</summary>

```
install -m 755 ~/opa-lab/opa_linux_amd64_static /usr/local/bin/opa
rm ~/opa-lab/opa_linux_amd64_static*
opa version
```{{exec}}

</details>

In the output, `Rego Version: v1` is the current syntax. Many older tutorials use v0, where rules are written without the `if` and `contains` keywords. Those examples need changes to run here.
