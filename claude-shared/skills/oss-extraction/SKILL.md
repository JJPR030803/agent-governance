---
name: oss-extraction
description: >
  Use this skill when Juan wants to extract, clean, or publish any internal qa-labs
  tool as a standalone open-source repository. Triggers include: "publish [tool]",
  "open source [tool]", "extract [tool] to its own repo", "write a README for [tool]",
  "what do I need to strip before publishing", "prepare [tool] for GitHub", or any
  question about making an internal qa-labs binary/script public. Also triggers when
  Juan asks to update the brag document with a "shipped" entry for a tool that was
  previously only "designed" or "bootstrapped". This skill covers the full extraction
  lifecycle: diagnosis (via Codex output), sanitization checklist, public repo
  scaffold, and brag document update.
---

# OSS Extraction Skill

This skill operationalizes the workflow for taking internal `qa-labs` tooling and
publishing it as standalone open-source projects under github.com/JJPR030803.

The full lifecycle has four phases:

1. **Diagnose** — interpret Codex diagnostic output
2. **Sanitize** — per-tool checklist of what must be removed or parameterized
3. **Scaffold** — public repo structure: README, LICENSE, CI workflow
4. **Brag update** — flip brag entry from "designed/bootstrapped" to "shipped"

---

## Diagnostic output — verified state as of 2026-05-29

The Codex diagnostic ran against the live repo. These are confirmed facts, not estimates.
Update this section when the diagnostic is re-run.

### Ranked candidates

| Rank | Tool | Generality | Effort | Ratio | Status |
|------|------|-----------|--------|-------|--------|
| 1 | `specguard` | 5 | 2 | 2.50 | No standalone README, no source tests — these are the only blockers |
| 2 | `ci` (artifact parser + PR reporter) | 4 | 3 | 1.33 | Needs branding/coupling cleanup; parser module registration configurable |
| 3 | `qa lint` (as polyglot-lint-hub) | 4 | 3 | 1.33 | Moderate effort to detach repo-relative path assumptions |
| 4 | `flow-atlas` | 3 | 4 | 0.75 | **Core is implemented** — blockers are productization, not missing code |
| 5 | `qa-agent-mcp` | 3 | 4 | 0.75 | Useful pattern; too repo-specific currently |
| 6 | `ing` | 2 | 5 | 0.40 | Deeply bound to org-specific overlays; defer post-refactor |
| 7 | Python OCR scripts | 2 | 4 | 0.50 | Domain-specific payloads; keep internal |

### Key finding: flow-atlas is already implemented

**The original assumption that `browser.ts`, `capture.ts`, `writer.ts` were pending
was wrong.** Codex confirmed all three are implemented and functional:
- `browser.ts` — session creation, HAR capture, storage state, teardown ✓
- `capture.ts` — DOM events, request/console capture, screenshot, grid context detection ✓
- `writer.ts` — FlowDocument materialization + summary builder ✓

The blockers are:
- `apps.config.ts` hardcodes internal app URLs
- `gridContext.component: 'ag-grid'` is a string literal, not a union/enum
- API path heuristics include `/ingeniapi/` pattern
- No automated tests in `flow-atlas/src/`

This changes the publish strategy: flow-atlas does NOT need to wait. It needs
sanitization + tests + README, then it ships.

### Confirmed coupling points per tool

**specguard:**
- Package scope marked internal/private — must be changed
- Rule patterns (`.only`, `.skip`) are hardcoded — expose as configurable flags
- No source-level tests in `tools/specguard/` (only consumed by Go wrapper tests)

**flow-atlas:**
- `apps.config.ts` — hardcoded internal app name → base URL map; must become user config
- `gridContext.component: 'ag-grid'` literal in schema → make a union string type
- `/api/, /ingeniapi/` path heuristics in capture logic → make configurable include/exclude regexes
- StorageState auth path is hardcoded → parameterize

**ci binary:**
- Org/product branding strings in docs and tests
- Internal repo identifiers in examples
- Parser module selection is fixed, not pluggable

---

## Phase 2 — Sanitize

### Universal pre-commit grep

Run this before any public commit, regardless of tool:

```bash
grep -rni "ingenia\|rrhh\|liset\|servicios\|ingeniapi" \
  --include="*.go" --include="*.ts" --include="*.js" \
  --include="*.toml" --include="*.yaml" --include="*.md" \
  . | grep -v ".git"
```

Must return empty. If not, fix each hit before proceeding.

### Universal pre-commit checklist

```
[ ] git log --all --oneline — confirm no internal commit messages expose sensitive info
    (if yes: git rebase -i --root, squash to single "initial commit" before first push)
[ ] No .env* files in git history (git log --all --full-history -- .env)
[ ] No internal CI secrets referenced in workflow files
[ ] go.mod module path matches public repo URL (not an internal path)
[ ] LICENSE file present: MIT, year 2026, "Juan Julián Paniagua Rico"
[ ] .gitignore covers: *.env, *.secret, storageState.json, testdata/*/real-*
[ ] README written and reviewed
[ ] At least one `go test ./...` or `npm test` passes from a clean checkout
    on a machine that has never touched the internal repo
```

### Tool-specific sanitization: specguard

```
Target repo:  github.com/JJPR030803/specguard
License:      MIT

[ ] Change package name from internal/private scope to public
[ ] Add CLI flag --rules (comma-separated: only,skip,todo — default: only,skip)
[ ] Add CLI flag --include / --exclude glob patterns for file filtering
[ ] Write source tests in tools/specguard/src/__tests__/:
      - recursive file walking test
      - regex hit: correct line/column reported
      - .only detection (it.only, test.only, describe.only)
      - .skip detection (it.skip, test.skip, describe.skip)
      - parser failure behavior (malformed TS → graceful error, not crash)
[ ] Write README (see scaffold template below)
[ ] Verify: `npx specguard --input ./src` works from a fresh npm install
[ ] v0.1.0 scope: .only + .skip rules + JSON reporter; defer plugin/rule-pack API
```

### Tool-specific sanitization: flow-atlas

```
Target repo:  github.com/JJPR030803/flow-atlas
License:      MIT

[ ] Replace apps.config.ts with a user-supplied config file:
    flow-atlas.config.ts (or .json) with { apps: { [name]: { baseUrl: string } } }
    Ship a flow-atlas.config.example.ts in the repo root
[ ] Change gridContext.component from 'ag-grid' literal to:
    type GridAdapter = 'ag-grid' | 'tanstack-table' | string
    (string allows forward compatibility without requiring an enum update)
[ ] Make API path heuristics configurable:
    config key: capture.apiPathIncludes: string[] (default: ['/api/'])
    remove hardcoded '/ingeniapi/' — that stays internal
[ ] Parameterize storageState path:
    CLI flag --storage-state <path>, default: ./storageState.json
[ ] Write at minimum one integration test per compiler output target:
    - record: produces valid flow.json + HAR
    - compile: produces valid *.spec.ts from a fixture flow.json
[ ] Write README (see scaffold template below)
[ ] v0.1.0 scope: record + compile commands + ag-grid adapter;
    defer TanStack adapter, k6 compiler target, chaos variants
```

### Tool-specific sanitization: ci binary

```
Target repo:  github.com/JJPR030803/ci-report
License:      Apache-2.0  ← Apache for infrastructure tools (patent clause protection)

[ ] Strip org branding from all user-visible strings (help text, report headers)
[ ] Remove internal repo names from examples and test fixtures
[ ] Make parser module selection configurable (flag or config key listing enabled parsers)
[ ] Separate concerns: extract github/ package as a standalone library first
    (PR comment upsert with size guard) — this is the highest-value generic piece
[ ] Write README
[ ] v0.1.0 scope: artifact parse + markdown render + GitHub upsert + size guard;
    defer multi-sink output (GitLab, Slack, etc.)
```

---

## Phase 3 — Scaffold

### README structure

Every public repo README leads with the pain, not the solution.
Never start with "This tool..." — start with what breaks without it.

```markdown
# [tool-name]

> [One-sentence pitch]

## The problem

[2–3 sentences on the specific failure mode. Concrete. No jargon.]

## How it works

[Data flow diagram or CLI invocation + output. Show, don't explain.]

## Installation

[For Node: npm install -g specguard or npx specguard]
[For Go: go install github.com/JJPR030803/[tool]@latest]

## Usage

[Minimal working example. One command. Real output.]

## Configuration

[Table: key | type | default | description]

## Why [tool] vs [closest alternative]

[One paragraph. Name the alternative. Be specific about the gap.]

## License

MIT
```

### specguard README lede

```markdown
# specguard

> Catch `it.only` and `test.only` before they silence your CI.

## The problem

A single `it.only` in a test file tells your runner to execute only that one test
and skip everything else — silently. Your CI goes green, your coverage drops, and
nobody notices until a regression ships.

ESLint has plugins for this, but they require config overhead and typically miss
the `.skip` family. specguard is a zero-config binary that reports findings as
machine-readable JSON and exits non-zero — ready to drop into any CI pipeline.
```

### flow-atlas README lede

```markdown
# flow-atlas

> Record real browser flows once. Compile them into reproducible Playwright specs
> with full context for every grid interaction.

## The problem

Playwright can't click what the DOM doesn't contain. When your application uses
ag-grid, only the rows currently scrolled into the viewport exist in the DOM.
Standard test recorders see a button labeled "Generate Report" and write a click
selector — but when that button only appears on rows where `status === 'active'`,
the recorded selector is wrong before the test even runs.

flow-atlas solves this by capturing the full ag-grid row context at the exact
moment of interaction: which row triggered the action, what its cell values were,
and which selector strategies are still valid after a re-render.
```

### CI workflow — Node.js (specguard)

```yaml
# .github/workflows/ci.yml
name: CI
on:
  push:
    branches: [main]
  pull_request:

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '20'
      - run: npm ci
      - run: npm test
      - run: npm run build
```

### CI workflow — TypeScript + Playwright (flow-atlas)

```yaml
# .github/workflows/ci.yml
name: CI
on:
  push:
    branches: [main]
  pull_request:

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '20'
      - run: npm ci
      - run: npx playwright install --with-deps chromium
      - run: npm test
      - run: npm run build
```

### CI workflow — Go (ci-report)

```yaml
# .github/workflows/ci.yml
name: CI
on:
  push:
    branches: [main]
  pull_request:

jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-go@v5
        with:
          go-version: '1.22'
      - run: go test ./...
      - run: go build ./...
```

---

## Phase 4 — Brag update

When a tool ships to a public repo, update its brag document entry.
Use the `ops-note-sync` skill to decrypt, edit, and re-encrypt `~/.brag/brag.md.gpg`.

1. Change "designed" or "bootstrapped" to "shipped" in the Raw and Reframe lines
2. Update the Evidence line:
   ```
   **Evidence:** github.com/JJPR030803/[repo-name] — public as of [date]
   ```
3. Update the Quarter narrative paragraph:
   ```
   Published [tool-name] as an open-source tool: [one-line what it solves].
   ```

### Brag entry update for flow-atlas (template)

**Current Reframe line:**
> "Designed a flow knowledge capture and distribution system for AI agents and
> testing tools (flow-atlas)..."

**Updated Reframe line after publish:**
> "Shipped flow-atlas (github.com/JJPR030803/flow-atlas) — a browser flow recorder
> and compiler for AI agents that solves ag-grid virtualized DOM context blindness
> in Playwright-based testing. Records full grid row context at interaction time;
> compiles to Playwright regression specs."

---

## What NOT to publish (confirmed by diagnostic)

- **Python OCR/NSS fixture scripts** — domain payload coupling is high; technique
  is interesting but not separable without a near-rewrite. Keep internal.
- **PHPStan extensions** — niche Laravel/Pest audience. Not a Platform Engineering
  portfolio signal. Publish only if there's a conference talk or blog post reason.
- **`ing` CLI** — deeply bound to org-specific overlays and repo layout. MigrateExternal
  refactor is still in progress. Publish after refactor stabilizes.
- **Sentry/Polars observability pipeline** — notebook format doesn't translate to a
  reusable tool. Sentry is a paid dependency. Defer.
- **`qa-agent-mcp`** — interesting pattern but repo-specific tool inventory. Defer
  until the MCP adapter space matures and the tool surface is stable.

---

## Publish order recommendation

Priority order (independent of calendar):

**Priority 1 — specguard** (ratio 2.50, minimal blockers)
- Add `--rules` flag, add source tests, write README, publish
- Shippable in an afternoon; highest generality-to-effort ratio

**Priority 2 — flow-atlas** (already implemented, highest portfolio impact)
- Sanitize three coupling points, add integration tests, write README, publish
- Portfolio anchor — ag-grid virtualized DOM is a real, documented, unsolved problem

**Priority 3 — ci-report** (only after specguard and flow-atlas are out and maintained)
- Extract the GitHub PR comment upsert as a standalone Go library first
- Only proceed if bandwidth allows
