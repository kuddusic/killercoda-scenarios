
Most applications have rules such as "only admins can delete documents". When those rules are scattered through application code, they are hard to find, change and test.

**Open Policy Agent (OPA)** moves them into one place. Your application asks OPA a question, and OPA answers it:

1. The application sends **input**, which is JSON that describes the request.
2. OPA evaluates your **policy**, along with any **data** you have loaded.
3. OPA returns a **decision**, which is also JSON.

OPA only decides. Your application still has to enforce the answer, for example by returning a 403.

Policies are written in a language called **Rego** (pronounced "ray-go").

In this scenario you build the access policy for a small document app. Each step has a short explanation, commands to run, and a task of your own. Press **CHECK** when you have done the task. You need basic Linux command line skills, and no OPA experience.
