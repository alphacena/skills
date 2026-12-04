---
name: git-workflow
description: Enforces a strict, developer-style git workflow (main/dev/feature/bugfix branches, fast-forward merges into dev, no pushing, no merging into main, no tags, open questions collected until the end of the session). Use before starting any new task in a git repository and whenever a git operation is about to happen: commit, branch, checkout, switch, merge, rebase, stash, reset, pull, fetch, tag, or a diverged or messy repository.
---

# Git Workflow

Use git like a careful human developer. Never hide work in stashes, throwaway branches or loose merges. Never interrupt implementation work with git questions.

## Branch model

| Branch | Purpose | Created from | Merged into |
|---|---|---|---|
| `main` | Releases only. Default branch. | — | Never locally (user merges on GitHub) |
| `dev` | Integration of all work | `main` | Never locally (user opens pull request to `main`) |
| `feature/<name>` | New features | `dev` | `dev`, fast-forward only |
| `bugfix/<name>` | Bug fixes | `dev` | `dev`, fast-forward only |

Names: lowercase, underscores, e.g. `feature/diagram_export`, `bugfix/broken_login`.

## Hard rules

- **Never push** (branches or tags). The user pushes.
- **Never merge into `main`**, never commit directly on `main` or `dev`.
- **Never create tags.** The user versions releases on GitHub.
- **Never destroy work**: no `reset --hard`, `stash`, `checkout -- <file>`, `restore`, `clean`, `branch -D`, `commit --amend`, and no `rebase` of anything already pushed.
- `git fetch` is always allowed. Never `git pull` (it can create merges); report remote changes instead.

## Allowed without asking

- Commit on `feature/*` and `bugfix/*` at logical checkpoints. Short imperative message: `Add diagram export to PNG`. Stage specific paths, never secrets, `.env` files or IDE folders.
- Create `feature/*` and `bugfix/*` branches from `dev`.
- Fast-forward merge a finished branch into `dev` and delete it.
- Rebase a **local, never-pushed** feature or bugfix branch onto `dev` so it can fast-forward.

## Before a new task: the absolute first action

The git check comes **before anything else**: before reading files, research, planning or any other tool call. The user must see the up-front question within seconds of sending the prompt, not minutes into the work.

1. First tool call of the task: use the `[git-workflow]` state the hook injected with the prompt (if missing: `bash ${CLAUDE_PLUGIN_ROOT}/scripts/git_state.sh`), then `git fetch; git log --oneline --graph --all -10`.
2. If there are uncommitted changes, or the current branch is an unfinished `feature/*` or `bugfix/*`: ask immediately and wait for the answer:
   - commit the uncommitted changes? and
   - **A.** merge current branch into `dev`, then branch fresh from `dev`; **B.** continue on top of the current branch; **C.** branch fresh from `dev`, leave current branch unmerged.
3. If `dev` does not exist: create it from `main` (`git branch dev main`).
4. Otherwise: `git switch dev && git switch -c feature/<name>` (or `bugfix/<name>`).

This is the only question asked up front. Everything else waits for the end.

## Finishing a branch

```bash
git switch feature/<name>
git rebase dev                     # only if dev moved on and branch was never pushed
git switch dev
git merge --ff-only feature/<name>
git branch -d feature/<name>
```
If the rebase hits conflicts: `git rebase --abort`, leave the branch unmerged, add it to the open items.

## When something needs the user: defer, never block

Do not stop to ask. Leave the problem untouched, keep working on a safe path, and record it as an open item. Examples:
- Branch created by mistake: leave it, continue on a correct branch, open item: "delete `feature/x`?"
- Local and remote diverged, or `dev`/`main` changed on GitHub: do not pull, rebase or merge; continue locally, open item.
- Anything on the "never destroy work" list seems necessary: work around it, open item.

## End of session report

Always finish with:
- Current branch, and commits and merges made this session.
- Branches waiting for the user to push (usually `dev`).
- **Open git items**: each with the situation and the proposed command, for the user to approve.
