# Act 1 — The Attack

> **Role:** You are an attacker (or a security researcher watching the clock).
> **Scene:** A developer just pushed a config file containing a live GitHub Personal Access Token (classic PAT) to a public repository. No defences are in place.

---

## What just happened

A developer ran:

```bash
# Developer's machine — a common mistake
echo "GITHUB_TOKEN=ghp_DEMO000000000000000000000000000000000000" >> config.env
git add config.env
git commit -m "fix: add missing config vars"
git push origin main
```

The push succeeded. The token is now in the repository's **public history** — and in every clone, fork, and CI checkout that pulls from main.

---

## The attack timeline

```
T+00s  → git push completes. Token is live in the public repo.
T+03s  → Automated bots (GitGuardian, truffleHog, custom scrapers) detect the pattern.
T+30s  → Attacker receives an alert or finds it via GitHub code search.
T+60s  → Attacker validates the token and begins reconnaissance.
T+90s  → All accessible repositories are enumerated.
T+05m  → Bulk clone of private repositories begins.
T+15m  → Secrets are harvested from cloned source code.
```

> Source: GitGuardian State of Secrets Sprawl 2025 — 45% of secrets in public repos are
> exploited within one hour of being committed.

---

## Attacker's playbook — run `simulate_attack.sh`

See [`simulate_attack.sh`](./simulate_attack.sh) for the full step-by-step attacker simulation with annotated output.

The attack uses only the GitHub REST API and standard git commands — no special tools required.

---

## Why classic PATs are so dangerous

A **classic Personal Access Token** grants the following by default when created with broad scopes:

| Scope granted    | What an attacker can do                                         |
|------------------|-----------------------------------------------------------------|
| `repo`           | Read **all** private repositories the user has access to       |
| `repo`           | Write to those repositories (inject backdoors, modify CI/CD)   |
| `read:org`       | Enumerate all organisations the user belongs to                |
| `gist`           | Read all secret gists                                          |
| `workflow`       | Modify GitHub Actions workflows                                 |

One stolen token → entire account blast radius.

---

## The fake token used in this demo

The token in `config.env` (`ghp_DEMO000000000000000000000000000000000000`) is a **deliberately invalid placeholder** — it will not authenticate against any GitHub account.

In a live demo, replace it with a real **revoked** token (revoke it immediately after creating it for demo purposes, then push — GitHub Secret Scanning will still fire on the pattern).
