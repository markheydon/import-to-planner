# Agent Instructions

Repository-specific operating rules for AI coding agents.

## Precedence (authoritative)

When guidance conflicts, resolve in this order:

1. `AGENTS.md` (this file)
2. `.specify/memory/constitution.md` - architecture governance
3. `CONVENTIONS.md` and `docs/engineering-policies.md` - coding, testing, and delivery
4. Other skill or workflow files (for example `.agents/skills/`, `.cursor/skills/`, `.specify/`)

Do not modify third-party-sourced skill bodies under `.agents/skills/aspire*`, `.agents/skills/playwright-cli/`, or `.cursor/skills/speckit-*` unless that is the only way to achieve the desired result or the maintainer has approved. Prefer updating this file for repo policy so upstream skill refreshes do not lose local overrides.

## Core Context

Read before non-trivial changes:

- `GOALS.md`
- `SCOPE.md`
- `CONVENTIONS.md`
- `adr/` - accepted decisions
- `docs/engineering-policies.md` - layer map, testing, format gates
- `docs/microsoft-graph-guidelines.md` - Graph adapter work
<!-- BEGIN STACK:SPECKIT -->
- `.specify/memory/constitution.md` - Spec Kit feature work (principles and quality gates)
<!-- END STACK:SPECKIT -->

## Repository overview

This repository contains a single-purpose Blazor app for importing tasks from CSV into Microsoft Planner.

## Language

UK English in documentation, comments, and user-facing text. Do not use the em dash (U+2014); see `CONVENTIONS.md` (Documentation). YAML examples must use spaces only (never tabs).

## Tech Stack

- .NET 10.0 (SDK pinned in `global.json`).
- xUnit v3 with Microsoft.Testing.Platform; NSubstitute when mocks are required; built-in asserts only.
- MudBlazor for UI; Aspire AppHost for local orchestration.

## Skills

### Configuration inventory

[`.cursor/settings.json`](.cursor/settings.json) enables Cursor plugin bundles for **dotnet-agent-skills**<!-- BEGIN STACK:ASPIRE --> and **aspire-skills/aspire**<!-- END STACK:ASPIRE -->. Plugin skills load from the Cursor plugin cache, **not** from `.agents/skills/`. Do not pin `gitRef` in settings unless the user explicitly asks; unpinned entries track current skills from official .NET<!-- BEGIN STACK:ASPIRE --> and Aspire<!-- END STACK:ASPIRE --> plugin sources.

| Source | In this repo |
| --- | --- |
| Project skills | [`.agents/skills/`](.agents/skills/) (authored in git) |
| .NET plugin bundles | `dotnet`, `dotnet-blazor`, `dotnet-test`, `dotnet-data`, `dotnet-nuget` |
<!-- BEGIN STACK:ASPIRE -->
| Aspire workflow bundle | `aspire-skills/aspire` (prefer over vendored `.agents/skills/aspire*` for routing) |
<!-- END STACK:ASPIRE -->
<!-- BEGIN STACK:SPECKIT -->
| Spec Kit | `.cursor/skills/speckit-*` after `specify init` (installer-managed) |
<!-- END STACK:SPECKIT -->
| `dotnet-inspect` companion | Vendored [`.agents/skills/dotnet-inspect/`](.agents/skills/dotnet-inspect/) |

`.github/` holds CI and governance only, not agent skills. The exception is [`.github/copilot-instructions.md`](.github/copilot-instructions.md), a pointer to this file for GitHub Copilot.

### Project skills

| Skill | Use when |
| --- | --- |
| `create-architectural-decision-record` | Creating or major-updating an ADR |
| `project-documentation` | Diátaxis and project-aware docs (README, `docs/`, placement) |
| `code-review` | PR or branch review before merge (see `.cursor/commands/loop-code-review.md`) |
| `implementation-guardrails` | Non-trivial implementation, refactors, analyzer/build fixes, new abstractions |
| `dotnet-inspect` | Evidence-first .NET package and API investigation |
| `mudblazor` | Blazor UI components, layout, dialogs, theming |
| `end-user-docs` | Public Hugo pages under `website/content/` |
| `github-issues` | Issue create/update, labels, dependencies (not default PR code review) |
| `github-issue-spec-seeds` | Issue bodies with specify/plan seeds for Spec Kit |
| `repo-readme-generator` | Root README generation or major restructuring |

### Precedence (repository guidance wins)

| Topic | Use first | Plugin skill only when |
| --- | --- | --- |
| Implementation / architecture | `implementation-guardrails` + constitution / engineering policies | `csharp-refactoring`, `csharp-expert`, `msbuild` for mechanical or build-specific work |
| Pre-merge review | `code-review` | - |
| Tests | `CONVENTIONS.md`, `.cursor/rules/testing.mdc`, `docs/engineering-policies.md` | `run-tests`, `platform-detection`, `code-testing`, `test-gap-analysis` |
| Blazor UI | `mudblazor` | - |
| Public docs | `end-user-docs` | - |
| NuGet / CPM | Explicit user approval in this file | `convert-to-cpm` when maintaining `Directory.Packages.props` |
<!-- BEGIN STACK:ASPIRE -->
| Aspire / AppHost | `aspire` plugin router + `dotnet-inspect` | - |
<!-- END STACK:ASPIRE -->

### Curated plugin routing

| Skill or bundle | Use when |
| --- | --- |
| `run-tests` | Choosing correct `dotnet test` / MTP flags for this solution |
| `platform-detection` | Uncertain test platform before running or filtering |
| `code-testing` | Writing or repairing xUnit tests (respect repo assert and mock rules) |
| `test-gap-analysis` | Checking whether tests would catch a production change |
| `csharp-refactoring` | Behaviour-preserving refactors (pair with `dotnet-breaking-changes` if public API) |
| `msbuild` | Build failures, targets, binlogs (not routine feature work) |
| `convert-to-cpm` | Central package management changes |
<!-- BEGIN STACK:ASPIRE -->
| `aspire`, `aspire-init`, `aspireify`, `aspire-orchestration`, `aspire-monitoring`, `aspire-deployment`, `aspire-project-v2-migration`, `aspire-terminals` | AppHost wiring, CLI lifecycle, logs, deploy, terminals |
<!-- END STACK:ASPIRE -->

<!-- BEGIN STACK:ASPIRE -->
## Aspire and dependencies

When a distributed app is modelled in a .NET Aspire AppHost, consume every integrated resource through the DI registrations and client types from the matching Aspire integration package. Do **not** construct connections from guessed or hard-coded connection strings when AppHost already models that resource.

Do not unit-test Aspire AppHost resource modelling or orchestration.

When the AppHost is running: after coding, testing, and validation, issue `aspire resource <resource> rebuild` for any .NET project resource that was modified.

<!-- END STACK:ASPIRE -->
### Central package management

Do not add or remove NuGet packages unless the user has explicitly instructed that work. When implementation **does** introduce packages, or when you are explicitly maintaining central versions:

- Add package versions only in `Directory.Packages.props`.
- Pin each newly introduced package at the **latest stable version** available when it is added.
- Before finishing dependency-related work, run `dotnet package list --outdated`, upgrade where appropriate, then run the full test suite after version changes.

<!-- BEGIN STACK:SPECKIT -->
## Spec Kit

The Dev Container includes the Specify CLI (`spec-kit` feature). Feature workflow assets live under `.specify/`, `.cursor/skills/speckit-*`, and `specs/`. Do not edit `.specify/` templates or Spec Kit skill sources unless the user explicitly asks.

Typical flow:

```text
/speckit-constitution → /speckit-specify → /speckit-plan → /speckit-tasks
  → (optional) do-analyse-after-tasks → do-implement → (optional) do-converge-after-implement
  → (optional) loop-code-review
```

During `/speckit.implement`, coding tasks MUST follow constitution, `docs/engineering-policies.md`, and `CONVENTIONS.md`. Public docs under `website/content/` MUST use the `end-user-docs` skill.

| Cursor command | Role |
| --- | --- |
| [do-analyse-after-tasks.md](.cursor/commands/do-analyse-after-tasks.md) | Optional pre-implementation audit of spec/plan/tasks |
| [do-implement.md](.cursor/commands/do-implement.md) | Implement `tasks.md` with branch, build/test, and PR conventions |
| [do-converge-after-implement.md](.cursor/commands/do-converge-after-implement.md) | Optional post-implement gap pass |
| [loop-code-review.md](.cursor/commands/loop-code-review.md) | Looped merge-readiness review |

<!-- END STACK:SPECKIT -->
## Task Routing

- **Code** (`src/`, `tests/`): `CONVENTIONS.md` and path-scoped rules in `.cursor/rules/`.
<!-- BEGIN STACK:SPECKIT -->
- **New product work:** Spec Kit under `specs/` when initialised; product code still follows `CONVENTIONS.md` and `implementation-guardrails`.
<!-- END STACK:SPECKIT -->
- **Documentation** (`docs/`): `project-documentation` skill.
- **Public site** (`website/content/`): `end-user-docs` skill.
- **ADRs** (`adr/*.md`): ADR skill only.
<!-- BEGIN STACK:SPECKIT -->
- **Feature specs** (`specs/**`): Spec Kit skills and constitution when present.
<!-- END STACK:SPECKIT -->

## Testing, coverage, and format

See [tests/README.md](tests/README.md) and [docs/engineering-policies.md](docs/engineering-policies.md). Before proposing or finalising any code change, agents MUST run:

```bash
dotnet format ImportToPlanner.slnx --no-restore --verify-no-changes --verbosity minimal
```

Pull request review comment handling: [CONTRIBUTING.md](CONTRIBUTING.md).

## Not allowed without explicit instruction

- Add or remove NuGet packages (except updating central versions in `Directory.Packages.props` when the user explicitly asks you to maintain dependencies).
- Modify CI/CD behaviour.
- Commit secrets or API keys.

## Pull request workflow

Follow [plan/PULL_REQUEST_POLICY.md](plan/PULL_REQUEST_POLICY.md) and [`.github/pull_request_template.md`](.github/pull_request_template.md).

Before opening a PR:

```bash
bash scripts/verify-no-em-dash.sh
dotnet format ImportToPlanner.slnx --no-restore --verify-no-changes --verbosity minimal
dotnet build ImportToPlanner.slnx -c Release -warnaserror
dotnet test ImportToPlanner.slnx -c Release --no-build
```

Title shape: `[Type] Imperative summary (#NNN)` with labels from [plan/LABEL_STRATEGY.md](plan/LABEL_STRATEGY.md).

All agent-authored pull requests require human review before merge.

## Optional stack removal

Remove optional stacks with repository scripts. Do not remove both stacks in one command; run each script separately when you are sure you do not need that stack.

<!-- BEGIN STACK:ASPIRE -->
### Aspire

Run:

```bash
bash scripts/remove-aspire.sh
```

Then commit the result and run build/test.

<!-- END STACK:ASPIRE -->
<!-- BEGIN STACK:SPECKIT -->
### Spec Kit

Run:

```bash
bash scripts/remove-spec-kit.sh
```

Then commit the result and run build/test. If `specify init` already ran, the script also deletes `.specify/`, `.cursor/skills/speckit-*`, and `specs/` when present.

<!-- END STACK:SPECKIT -->
### Em dash CI rule

Run:

```bash
bash scripts/remove-no-em-dash-ci.sh
```

Or delete [`.github/workflows/no-em-dash.yml`](.github/workflows/no-em-dash.yml) manually.