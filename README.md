# Skills

This repository is the source for the project-specific skills below.

## Repository Skills

Install globally with:

```bash
npx skills add mokronos/skills -s arch-check -g -y -a opencode -a codex -a claude-code
npx skills add mokronos/skills -s dev-servers -g -y -a opencode -a codex -a claude-code
npx skills add mokronos/skills -s effect -g -y -a opencode -a codex -a claude-code
npx skills add mokronos/skills -s effect-setup -g -y -a opencode -a codex -a claude-code
npx skills add mokronos/skills -s effect-workflows -g -y -a opencode -a codex -a claude-code
npx skills add mokronos/skills -s friction-feedback -g -y -a opencode -a codex -a claude-code
npx skills add mokronos/skills -s game-fundamentals -g -y -a opencode -a codex -a claude-code
npx skills add mokronos/skills -s landing-page -g -y -a opencode -a codex -a claude-code
npx skills add mokronos/skills -s logging-best-practices -g -y -a opencode -a codex -a claude-code
npx skills add mokronos/skills -s quality-code -g -y -a opencode -a codex -a claude-code
```

`quality-code` and `logging-best-practices` are condensed rewrites of the skills by
[RhysSullivan](https://github.com/RhysSullivan/skills) and
[boristane](https://github.com/boristane/agent-skills).

Update all global skills with:

```bash
npx skills update -g -y
```

### Optional Skills

Skills with `metadata.internal: true` are left out of default installs. Install one with:

```bash
INSTALL_INTERNAL_SKILLS=1 npx skills add mokronos/skills -s game-sync -g -y -a opencode -a codex -a claude-code
```

- `game-sync`: sends finished games to another PC. Only needed when playing on a different computer than the one that builds them.

## Base Agent Instructions

The global instructions for every agent live in [`agents/base.AGENTS.md`](https://github.com/mokronos/.dotfiles/blob/main/agents/base.AGENTS.md) in the dotfiles.

## External Skills

```bash
npx skills add cursor/plugins -s unslop -g -y -a opencode -a codex -a claude-code
npx skills add mattpocock/skills -s domain-modeling -g -y -a opencode -a codex -a claude-code
npx skills add mattpocock/skills -s grill-me -g -y -a opencode -a codex -a claude-code
npx skills add mattpocock/skills -s grilling -g -y -a opencode -a codex -a claude-code
npx skills add mattpocock/skills -s grill-with-docs -g -y -a opencode -a codex -a claude-code
npx skills add mattpocock/skills -s improve-codebase-architecture -g -y -a opencode -a codex -a claude-code
npx skills add mattpocock/skills -s retro -g -y -a opencode -a codex -a claude-code
npx skills add mattpocock/skills -s to-spec -g -y -a opencode -a codex -a claude-code
npx skills add mattpocock/skills -s to-tickets -g -y -a opencode -a codex -a claude-code
npx skills add t3dotgg/tstack -s babysit-pr -g -y -a opencode -a codex -a claude-code
npx skills add t3dotgg/tstack -s file-pr -g -y -a opencode -a codex -a claude-code
npx skills add t3dotgg/tstack -s full-send -g -y -a opencode -a codex -a claude-code
npx skills add t3dotgg/tstack -s full-stop -g -y -a opencode -a codex -a claude-code
npx skills add t3dotgg/tstack -s leaving-pr-comments -g -y -a opencode -a codex -a claude-code
npx skills add vercel-labs/skills -s find-skills -g -y -a opencode -a codex -a claude-code
```

## Global Inventory

Snapshot from `npx skills ls -g --json` on 2026-08-14. These skills are currently
available to OpenCode or Codex:

- `domain-modeling`
- `effect-setup`
- `find-skills`
- `frontend-design`
- `grill-me`
- `grill-with-docs`
- `grilling`
- `improve-codebase-architecture`
- `landing-page`
- `logging-best-practices`
- `plannotator-annotate`
- `plannotator-last`
- `plannotator-review`
- `quality-code`

The following skills are installed for another agent and are not part of the
OpenCode/Codex restore commands above:

- `dogfood`
- `yuanbao`
