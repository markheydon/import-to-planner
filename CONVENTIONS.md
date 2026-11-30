> Coding and design conventions for this repository.

# Conventions

**Project:** Import To Planner
**Last updated:** 2026-11-30

When in doubt, follow this file. Significant architecture changes need an ADR or constitution update. Layer rules, bUnit expectations, and coverage policy live in [docs/engineering-policies.md](docs/engineering-policies.md); architecture principles in [.specify/memory/constitution.md](.specify/memory/constitution.md).

---

## Project structure

```
src/
├── ImportToPlanner.AppHost/
├── ImportToPlanner.Web/
├── ImportToPlanner.Application/
├── ImportToPlanner.Domain/
├── ImportToPlanner.Infrastructure.Graph/
└── ImportToPlanner.Commercial/

tests/
├── ImportToPlanner.Tests/
├── ImportToPlanner.Web.Tests/
├── ImportToPlanner.E2E.Tests/   # Playwright browser journeys (optional in dev container)
└── …

website/content/     # Hugo public docs
specs/               # Spec Kit feature folders
docs/                # Engineering documentation
```

---

## Target framework

- **`net10.0` only** for all solution projects; SDK pinned in [`global.json`](global.json) with `rollForward: latestFeature`.
- CI and the Dev Container target .NET 10; no secondary framework install is required today.

---

## C# patterns

- **Async/await** for I/O; propagate `CancellationToken` on public async APIs.
- **Nullable reference types** enabled (`Directory.Build.props`).
- **Treat warnings as errors** in all projects.
- **XML documentation** on public API members.
- **Clean Architecture:** Web / Infrastructure.Graph / Commercial → Application → Domain (see engineering policies).
- **Microsoft Graph:** [docs/microsoft-graph-guidelines.md](docs/microsoft-graph-guidelines.md).
- **Blazor UI:** MudBlazor via `.agents/skills/mudblazor/SKILL.md` before custom CSS or raw HTML.

Before finalising code changes:

```bash
dotnet format ImportToPlanner.slnx --no-restore --verify-no-changes --verbosity minimal
```

---

## Testing

- **xUnit v3** with Microsoft.Testing.Platform.
- **NSubstitute** when mocks are required.
- **Built-in `Assert` only** - no FluentAssertions, Shouldly, Moq, NUnit, or MSTest.
- **bUnit** for Blazor unit tests where appropriate.
- No Aspire AppHost unit tests; Playwright only for explicit end-to-end journeys.
- See [tests/README.md](tests/README.md) and [docs/engineering-policies.md](docs/engineering-policies.md).

---

## Documentation

- UK English in docs and comments.
- Do not use the em dash (Unicode U+2014) in user-facing text, code comments, or documentation in product and project-owned scope: `src/`, `tests/`, `docs/`, `adr/`, `specs/`, `plan/`, `.github/`, `website/content/`, `.devcontainer/`, `scripts/`, project skills under `.agents/skills/` (excluding vendored Aspire and Playwright bundles), `.cursor/rules`, `.cursor/commands`, `.cursor/settings.json`, and root markdown such as `AGENTS.md`. CI does not scan installer- or vendor-owned trees (`.specify/`, `.cursor/skills/`, vendored skill folders under `.agents/skills/`); see [`scripts/verify-no-em-dash.sh`](scripts/verify-no-em-dash.sh) for the authoritative scope. Use spaced ASCII hyphen ` - ` for prose breaks; use a single `-` for empty or missing UI values (for example table placeholders). Run the script before large doc edits. To drop the CI check, delete [`.github/workflows/no-em-dash.yml`](.github/workflows/no-em-dash.yml).
- Internal engineering docs in `docs/`; public end-user pages in `website/content/` via `end-user-docs` skill.
- User-facing docs placement: `.agents/skills/project-documentation/` and `.agents/skills/end-user-docs/`.