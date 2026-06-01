# agent-governance

> Shared governance substrate for Claude Code and Codex across a multi-repo project.

## The problem

When you run Claude Code and Codex across multiple repos in a monorepo, each agent
needs the same role contract, safety hooks, policies, and skills — but maintaining
copies per repo causes drift. One hook gets updated in `qa-labs`, others don't.
The security policy diverges from the pentest scope file. You burn time syncing.

This repo is the single source of truth. One directory per agent, synced to every
repo that needs it.

## Structure

```
claude-shared/    ← synced to .claude-shared/ in each repo
  CLAUDE.md       ← role contract for Claude Code
  AGENTS.md       ← cross-tool agent context
  settings.json   ← permissions + hooks
  mcp.json        ← MCP server configuration
  hooks/          ← PreToolUse / PostToolUse hook scripts
  policies/       ← arm-modes, pentest-scope, pii-handling, handoff-protocol
  skills/         ← Claude Code skills (SKILL.md per skill)
  commands/       ← slash command definitions
  agents/         ← sub-agent role definitions
  scripts/        ← sync-claude.sh, lint-claude.sh

codex-shared/     ← synced to .codex-shared/ in each repo
  CODEX.md        ← role contract for Codex
  AGENTS.md       ← cross-tool agent context
  settings.json   ← permissions + hooks
  mcp.json        ← MCP server configuration
  hooks/          ← same hook set, Codex-flavored
  policies/       ← same policy set
  skills/         ← Codex-accessible skills
  commands/       ← slash command definitions
  scripts/        ← sync scripts
```

## Setup

### 1. Configure for your project

Edit these files before first use:

| File | What to set |
|---|---|
| `claude-shared/repos.txt` | One repo name per line |
| `claude-shared/mcp.json` | Your monorepo path, DB connection string |
| `claude-shared/policies/pentest-scope.md` | Your domain patterns and CIDR ranges |
| `claude-shared/policies/pii-handling.md` | Your org's PII scope |
| `claude-shared/CLAUDE.md` | Replace `[Your Project]` with your project name |
| `claude-shared/AGENTS.md` | Your stack + repo list |

Repeat for `codex-shared/`.

### 2. Sync to your repos

```bash
# From within any repo that has .claude-shared/ symlinked or copied:
make sync-claude   # calls claude-shared/scripts/sync-claude.sh
```

Or run the script directly:

```bash
bash claude-shared/scripts/sync-claude.sh
```

### 3. Private skill payloads

Some skills (e.g. `ops-note-sync`) use a GPG-encrypted payload. Generate your own:

```bash
gpg --symmetric --cipher-algo AES256 your-payload.md
# place the .gpg file at claude-shared/skills/ops-note-sync/payload.md.gpg
```

The `.gpg` file is gitignored in this repo — bring your own.

## Key policies

- **Claude = planner/reviewer.** Codex = implementer. No source code written by Claude by default.
- **Arm modes** gate escalating write permissions (`ci-arm`, `pentest-arm`, `hotfix-arm`).
- **Hooks** run on every tool call: deny destructive commands, enforce network scope, audit arm mode use.
- **PII and security findings** are never posted to GitHub Issues or external chat without explicit review.

## License

MIT — Juan Julián Paniagua Rico, 2026
