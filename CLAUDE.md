# Conventions for this repo

This repo holds agent skills. Every skill is a folder containing a `SKILL.md`,
optionally alongside reference files it links to.

## Buckets

Skills live in bucket folders under `skills/`:

- `engineering/` — **promoted**: shipped in the Claude Code plugin
- `in-progress/` — drafts not yet ready to ship

## Rules

- Every skill in a promoted bucket must have:
  1. an entry in the top-level `README.md`, with the skill name linked to its `SKILL.md`
  2. an entry in `.claude-plugin/plugin.json`'s `skills` array
  3. a one-line entry in its bucket's `README.md`
- Skills in `in-progress/` must appear in **neither** the top-level `README.md`
  nor `plugin.json`.
- The folder name, the `name:` in `SKILL.md`'s frontmatter, and the path in
  `plugin.json` must all match.

## SKILL.md frontmatter

```yaml
---
name: skill-name          # kebab-case, matches the folder name
description: >-           # when to use it — this is the only text the model
                          # sees before deciding to load the skill, so write
                          # triggers into it, not just a summary
---
```

Add `disable-model-invocation: true` for a skill that should only be reachable
when the human types `/skill-name`.

## Writing a skill

- Write for an agent, not a human reader: decisions and rules, not prose.
- Prefer imperative rules ("Never edit generated files") over description.
- Keep `SKILL.md` short. Push detail into sibling files and link to them, so the
  agent only pays for what it needs.
- Name the failure modes. A skill earns its keep by stopping a specific mistake.

## Releasing

When bumping the version, keep `.claude-plugin/plugin.json`'s `version` in sync —
Claude uses it to decide when installed users see an update. Then run:

```bash
claude plugin validate . --strict
```
