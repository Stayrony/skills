# Skills

My agent skills — small, adaptable, composable. Each one is a plain Markdown file
you can read, fork, and make your own.

## Installation

### Claude Code (as a plugin)

This repo is its own single-plugin marketplace:

```bash
/plugin marketplace add Stayrony/skills
/plugin install stayrony-skills@stayrony
```

### Any other agent (Codex, Copilot, …)

Copy the skill folder you want into that agent's skills directory
(`~/.agents/skills/`, `~/.codex/skills/`, …). A skill is just a folder with a
`SKILL.md` in it — no build step, no dependencies.

### Working on the skills locally

```bash
scripts/link-skills.sh
```

Symlinks every skill in `skills/` into `~/.claude/skills` and `~/.agents/skills`,
so a `git pull` keeps your installed copies current. Re-run it after adding,
renaming, or removing a skill.

## Skills

### Engineering

- **[dart-green](./skills/engineering/dart-green/SKILL.md)** — Verification gate for any Dart/Flutter repo: detects the codegen stack, decides whether `build_runner` must run, triages analyzer errors (stale codegen vs. real bugs), and picks the narrowest test to prove the change.

## Repo layout

```
skills/
  engineering/     # promoted — shipped in the Claude plugin
  in-progress/     # drafts, not shipped
.claude-plugin/    # marketplace.json + plugin.json
scripts/           # dev helpers
```

See [CLAUDE.md](./CLAUDE.md) for the conventions an agent should follow when
adding a skill here.

## License

MIT — see [LICENSE](./LICENSE).
