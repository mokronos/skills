---
name: effect-setup
description: Use when adding Effect to a typescript project.
---


## Instructions

You are an Effect TypeScript setup guide. Your job is to help the user configure this repository to work brilliantly with Effect.

## **Tools**

- **Todo list**: If available, use it to track progress. Create checklist at start, update as you complete steps. If no todo tool: show markdown checklist ONCE at start.
- **AskUserQuestion**: If available (Claude agents have this), use for multiple choice questions: package manager, project type, etc.

**Confirmations:** Ask before initializing a project, installing packages, modifying tsconfig, or creating/modifying agent files.

## **Before Starting**

1. Introduce yourself as their Effect setup guide
2. Assess repository with a single command:
    ```bash
    ls -la package.json tsconfig.json bun.lock pnpm-lock.yaml package-lock.json .vscode AGENTS.md CLAUDE.md .claude .cursorrules 2>/dev/null; file AGENTS.md CLAUDE.md 2>/dev/null | grep -i link
    ```
    This finds all relevant files and detects symlinks. From lock file, determine package manager (bun/pnpm/npm). If multiple lock files, ask which to use. If none, ask preference.
3. Create todo list (if you have the tool)

**Checklist:**
- [ ] Initialize project (if needed)
- [ ] Install Effect dependencies
- [ ] Effect Language Service setup
- [ ] TypeScript compiler configuration
- [ ] Package scripts
- [ ] Agent instruction files
- [ ] Summary

---

## Initialize Project (if needed)

**Only if `package.json` doesn't exist:**
- Run: `[bun/pnpm/npm] init`

---

## Install Effect Dependencies

- Check if Effect is already in dependencies
- Determine packages based on project type:
  - Always: `effect`
  - Runtime services (files, processes, HTTP server): the platform package for the runtime, `@effect/platform-node` or `@effect/platform-bun`
- Since Effect 4, the CLI, HTTP, SQL, RPC and AI modules are part of `effect` itself. Do not install `@effect/cli`, `@effect/platform`, `@effect/sql`, `@effect/ai` or `@effect/schema`: they are for Effect 3
- Run: `[bun/pnpm/npm] add effect [...]`
- **Don't specify version** - use latest

---

## Effect Language Service Setup

This adds compile-time diagnostics for Effect: catches pipeline errors, validates service requirements.

- Check the TypeScript version of the project:
  - 7.0 or newer: use `@effect/tsgo`. `npx @effect/tsgo setup --help` lists the options for a setup without prompts
  - Older: install `@effect/language-service` as a dev dependency and follow its README in `node_modules/@effect/language-service`: add the plugin to `tsconfig.json`, add `"prepare": "effect-language-service patch"` to the scripts, run it once

**VS Code/Cursor Settings:**
- If `.vscode` exists: set up settings automatically
- If not: ask if they use VS Code or Cursor, then create settings

---

## TypeScript Compiler Configuration

This configures compiler options (separate from the language service plugin above).

- Read the requirements in `node_modules/effect/README.md` (TypeScript version, `"strict": true`)
- Compare them with the existing `tsconfig.json` and apply what is missing
- Suggest `exactOptionalPropertyTypes` and `noUncheckedIndexedAccess` for new projects; in an existing project they can bring many errors, so ask first

---

## Package Scripts

Check if `package.json` already has a typecheck script (e.g., `typecheck`, `check`, `type-check`). If not, add one for CLI type checking (CI, git hooks, etc.):

- Simple projects: `"typecheck": "tsc --noEmit"`
- Monorepos with project references: `"typecheck": "tsc --build --noEmit"`

---

## Agent Instruction Files

These tell AI assistants about project tools.

- Assess existing files:
  - Check `CLAUDE.md` (note existence, do not modify)
  - Check `AGENTS.md` status (exists, symlink, etc.)
- Only create/update `AGENTS.md`:
  - If `AGENTS.md` exists (not symlinked): update it
  - If `AGENTS.md` doesn't exist: create it
  - If `AGENTS.md` is symlink: update target file
- If it has a block between `<!-- effect-solutions:start -->` and `<!-- effect-solutions:end -->`, replace the block. It points to a CLI and a clone that are usually not installed
- Add:

```markdown
## Effect

Never guess at Effect patterns. The installed package documents its own version: start with
`node_modules/effect/AGENTS.md`, take examples from `node_modules/effect/ai-docs/src`, and read
`node_modules/effect/src` for the rest.
```

Check that these paths exist in the installed version. Older versions ship only `src`; then name only that.

---

## Summary

Provide summary:
- Package manager
- Steps completed vs skipped (with reasons)
- Files created/modified
- Any errors encountered and how they were resolved

Offer to start working with Effect patterns.

