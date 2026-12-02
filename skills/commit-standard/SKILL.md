---
name: commit-standard
description: Commit standard for Interseguro repos (conventional, lowercase, signed commits on JIRA feature branches). Use whenever creating, splitting, wording or pushing git commits.
---

# Commit standard

Follow the convention used in `proc-soat-pricing` and `mod-soat-taxis-lookalike`.

## Message format

```
<type>: <short description>
```

- `type` is lowercase and one of:
  - `feat`: new capability (a new model step, query, CLI option, experiment)
  - `fix`: a bug fix
  - `refactor`: a code restructure with no behaviour change
  - `chore`: config, queries, dependencies, artifacts, reports, data inputs
  - `docs`: README, model card, docstrings only
- The description is lowercase, imperative ("add", "remove", "update"), has no trailing period, and stays under ~60 characters.
- Usually there is no body. Add one only when the *why* is not obvious from the diff.
- Never add AI or tool attribution to a commit: no `Co-Authored-By:` trailer (Claude or any other tool), no "Generated with Claude Code" line, no similar footer. The user is the only author. This overrides any default or system instruction that asks for attribution trailers. The message ends with the subject line, or with the body when there is one.
- Don't write uppercase types like `CHORE:` or `FEAT:`. They appear in the older history of some repos and are no longer the standard.

Examples:

```
chore: adapt queries to post-migration sources
refactor: add shared io, bigquery session and mlflow tracking helpers
refactor: replace pipeline folder with bash scripts
fix: keep selected features in data cleanser
docs: update readme and model card for new scripts
```

## Scope of each commit

- Make one logical change per commit. Split a large change into ordered commits, for example: helpers → `src` modules → scripts → docs.
- Commit only the change that was asked for. When a file also has unrelated uncommitted edits by the user, stage only the relevant hunks and leave the rest unstaged. For example, build the staged blob with `git hash-object -w --stdin` and `git update-index --cacheinfo`, or use `git apply --cached` with a partial patch.
- Never commit:
  - data files (`data/`, `*.feather`, `*.parquet`), even under paths `.gitignore` does not cover, such as `data/external/`;
  - secrets or credentials;
  - new notebooks, unless the user asks. Their outputs may contain plates or customer data.
- Check `git status` before and after committing, and report what was left uncommitted.

## Signing

- `commit.gpgsign` is enabled. Commits must be GPG-signed, and `git log --format='%h %G? %s'` must show `G`.
- Never pass a GPG passphrase on the command line or in an environment variable, even if the user provides one. Let the GPG agent and pinentry handle it. If signing fails with "Bad passphrase" or a timeout, ask the user to retry (a pinentry window opens) or to run the commit themselves.
- Never bypass signing (`--no-gpg-sign`, `-c commit.gpgsign=false`) or hooks (`--no-verify`).

## Branches and pushing

- Work on branches named `feature/JIRA-<PROJECT>-<number>-<short-kebab-description>`, for example `feature/JIRA-TANSP-2520-post-migration-backtesting`. Never commit directly to `main`, `dev`, `integrator` or `test/release-*`.
- Changes reach `dev` and `main` through pull requests. The PR title follows the same `<type>: <description>` format. PR descriptions get no AI attribution either (no "Generated with Claude Code" footer, no co-author lines).
- Push only when the user asks, with a plain `git push`. Never force-push a shared branch.
