# git-workflow (Claude Code plugin)

Makes coding agents use git like a careful developer:

- `main` = releases only, `dev` = integration, `feature/<name>` and `bugfix/<name>` branch from `dev`.
- Agent commits and fast-forward merges into `dev` on its own. Never pushes, never merges into `main`, never creates tags.
- Agent checks git state as its very first action and asks one up-front question (commit leftovers? merge / continue / new branch?). All other questions are collected until the end of the session.

Contents: the skill (`skills/git-workflow/SKILL.md`) plus a hook (`hooks/hooks.json`) that runs `scripts/git_state.sh` on every prompt and injects the git state into the agent's context. Install the plugin, not just the `SKILL.md`, or the hook is missing.

## Install

```
/plugin marketplace add alphacena/skills
/plugin install git-workflow@alphacena-skills
```

Update: `/plugin marketplace update alphacena-skills`, then `/reload-plugins`.

## Turn it off or on per repository

The setting `enabledPlugins` decides. Project settings override user settings; `.claude/settings.local.json` overrides both.

**Active everywhere, off in one repository** — in that repository's `.claude/settings.json` (shared through git) or `.claude/settings.local.json` (only you):

```json
{ "enabledPlugins": { "git-workflow@alphacena-skills": false } }
```

**Off everywhere, on in chosen repositories** — in `~/.claude/settings.json` set it to `false`, then in each chosen repository's `.claude/settings.json` set it to `true`.

Shortcut for the current repository, only for you: `claude plugin disable git-workflow@alphacena-skills --scope local`.
