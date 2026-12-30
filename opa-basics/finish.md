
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
