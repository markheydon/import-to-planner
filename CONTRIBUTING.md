# Contributing to Import To Planner

Thank you for your interest in contributing! This is a solo-maintained project, massively helped by GitHub Copilot! Contributions are welcome but will be reviewed carefully to ensure they fit the project's goals and standards.

---

## Getting Started

### Prerequisites

- [.NET 10 SDK](https://dotnet.microsoft.com/download/dotnet/10.0).
- A **Microsoft 365 account** with access to Microsoft Planner and the Microsoft Graph API only if you need to test real Graph functionality.
- An **Entra ID app registration** with the appropriate delegated permissions only if you are working on authentication or Graph integration.

### Recommended first run

If you are using VS Code, start with the first Aspire profile in [.vscode/launch.json](.vscode/launch.json). That is the recommended contributor entry point because it wires storage and web resources consistently while keeping authority-specific sign-in profiles one click away.

If you prefer the CLI, run the full validation baseline and then start the AppHost:

```bash
dotnet restore ImportToPlanner.slnx
dotnet format ImportToPlanner.slnx --no-restore --verify-no-changes --verbosity minimal
dotnet build ImportToPlanner.slnx
dotnet test ImportToPlanner.slnx
aspire run
```

If you prefer a containerised development environment, GitHub Codespaces is supported through
[`.devcontainer/devcontainer.json`](.devcontainer/devcontainer.json). The Dev Container
includes the .NET 10 SDK image, Aspire CLI, Spec Kit (`specify`), Docker-in-Docker (for
Azurite), GitHub CLI, Azure CLI, and dev-agent tooling via markheydon Dev Container features.
Spec Kit is installed by the container feature; you do not need a separate `uv` or
`setup-spec-kit.sh` step.

Aspire CLI, Spec Kit, and dev-agent tooling are supplied by pinned
[markheydon Dev Container features](https://github.com/markheydon/devcontainer-features) referenced in
[`devcontainer-lock.json`](.devcontainer/devcontainer-lock.json). Upgrade those features deliberately
(rebuild the container and run the full validation baseline) rather than floating unpinned tags in
`devcontainer.json`. The base image is `mcr.microsoft.com/devcontainers/dotnet:10.0`, which includes
PowerShell (`pwsh`) used by Playwright browser install when you opt in with `INSTALL_PLAYWRIGHT_E2E=1`.

### Optional local tooling

- Aspire CLI (`aspire`) is recommended for contributor workflows. The AppHost and VS Code launch profiles use it to run authority-based sign-in paths with consistent storage wiring.
- GitHub CLI (`gh`) for issue and pull request workflows.
- Node.js (LTS) for local JavaScript syntax checks that mirror CI.

For the current AppHost in this repository, a container runtime is required for local Azurite emulation. `aspire doctor` may report `No container runtime detected` as a generic prerequisite warning, especially in Codespaces.

If you plan to use AI tooling that benefits from Aspire agent setup, run `aspire agent init` locally in your environment. This repository does not commit Aspire agent or MCP configuration by default.

For where agent skills, instructions, and Spec Kit assets live in this repository, see
[AGENTS.md](AGENTS.md) (especially **Skills**).

For the full developer quick-start, including when to use Aspire versus plain local execution and how authority configuration affects behaviour, see [docs/developer-quickstart.md](docs/developer-quickstart.md).

### Building and running tests

Run formatting validation before every commit or pull request update. CI enforces formatting and will fail if this step is skipped.

For coding agents and scripted workflows, treat the following command as mandatory after code edits:

```bash
dotnet format ImportToPlanner.slnx --no-restore --verify-no-changes --verbosity minimal
```

Then run the full baseline:

```bash
bash scripts/verify-no-em-dash.sh
dotnet restore ImportToPlanner.slnx
dotnet format ImportToPlanner.slnx --no-restore --verify-no-changes --verbosity minimal
dotnet build ImportToPlanner.slnx
dotnet test ImportToPlanner.slnx
git ls-files '*.js' | xargs -n1 node --check
```

To run the web app locally with a specific tenant authority:

```bash
dotnet user-secrets set "AzureAd:TenantId" "<tenant-id-or-domain>" --project src/ImportToPlanner.Web
dotnet run --project src/ImportToPlanner.Web/ImportToPlanner.Web.csproj
```

If you need to work against a real tenant, see the Graph setup guidance in `README.md` and keep the `Storage:*` settings intact.

---

## Reporting Bugs

Please use [GitHub Issues](https://github.com/markheydon/import-to-planner/issues/new/choose) and select the **Bug Report** template. Include as much detail as possible:

- Steps to reproduce.
- Expected vs actual behaviour.
- .NET SDK version and operating system.
- Any relevant CSV input (redact any sensitive data).

---

## Suggesting Features

Open a [GitHub Issue](https://github.com/markheydon/import-to-planner/issues/new/choose) using the **Feature Request** template. Describe the use case clearly - feature requests are evaluated against the project's single-use utility scope.

---

## Pull Request Process

Follow [plan/PULL_REQUEST_POLICY.md](plan/PULL_REQUEST_POLICY.md) for title shape, labels, and the
agent pre-merge checklist. Label names are defined in [plan/LABEL_STRATEGY.md](plan/LABEL_STRATEGY.md).

1. **Fork** the repository and create your branch from `main`.
2. **Target `main`** - all PRs must target the `main` branch.
3. **Linear history only** - squash or rebase your commits before opening a PR. Merge commits are not permitted (enforced by the branch ruleset).
4. **Keep PRs focused and small** - one logical change per PR makes review faster and safer.
5. **All CI checks must pass** - the `Build and Test` workflow must be green before a PR can merge.
6. **Copilot code review** - an automated Copilot review will be requested on every PR. Address any findings before requesting a human review.
7. Open the PR and fill in the description clearly explaining what the change does and why.
8. If your change affects contributor setup or local development behaviour, update `README.md` and/or this file in the same PR.

---

## PR Review Comment Handling

- When addressing pull request review threads, reply in-thread only.
- Never use top-level PR/issue comments as a substitute for thread replies.
- If tooling cannot post an in-thread reply, stop and report the limitation with draft reply text for the affected thread(s).
- Do not resolve a review thread unless an in-thread reply has been posted.

### UI shell and framework styling checks

- Before requesting a CSS reintroduction for framework-level elements, verify whether styling is already provided by loaded framework or component-library assets.
- In this repository, `#blazor-error-ui` styling is provided by MudBlazor via `_content/MudBlazor/MudBlazor.min.css`, referenced in `src/ImportToPlanner.Web/Components/App.razor`.
- Do not add local fallback CSS for `#blazor-error-ui` unless the MudBlazor stylesheet reference is removed or replaced.
- Prefer validating effective runtime behaviour in the browser before raising review feedback based only on static markup.


---

## Coding Standards

### C# conventions

- Follow standard [C# coding conventions](https://learn.microsoft.com/dotnet/csharp/fundamentals/coding-style/coding-conventions).
- Use modern C# language features supported by .NET 10.
- Prefer `async`/`await` end-to-end for I/O work; avoid `.Result`, `.Wait()`, or `.GetAwaiter().GetResult()`.
- Propagate `CancellationToken` where long-running or cancellable work is involved.

### Clean architecture

This project follows a strict layered clean architecture. Respect the existing layer boundaries:

| Project | Layer | Responsibility |
|---------|-------|----------------|
| `ImportToPlanner.Domain` | Domain | Entities, value objects, business rules |
| `ImportToPlanner.Application` | Application | Use-case orchestration, application interfaces |
| `ImportToPlanner.Infrastructure.Graph` | Infrastructure | CSV parsing and Microsoft Graph adapters |
| `ImportToPlanner.Commercial` | Infrastructure | Hosted commercial accounts and credit persistence |
| `ImportToPlanner.Web` | Presentation | Blazor UI delivery only |

- **No business logic in `ImportToPlanner.Web`** - UI components should delegate to application services.
- Dependencies must point inward: `Web` / `Infrastructure.Graph` / `Commercial` → `Application` → `Domain`.
- Do not place framework, Graph SDK, or EF/ORM concerns inside `Application` or `Domain`.

### Tests

- New features and bug fixes should include unit tests in `tests/ImportToPlanner.Tests`
  or Blazor component tests in `tests/ImportToPlanner.Web.Tests` when UI behaviour
  changes.
- Tests use [xUnit v3](https://xunit.net/) with built-in `Assert` methods and
  [NSubstitute](https://nsubstitute.github.io/) for interface doubles.
- Do not introduce FluentAssertions, AwesomeAssertions, Shouldly, Moq, NUnit, or MSTest.
- AppHost modelling and orchestration are not tested. End-to-end coverage uses C#
  Playwright in `tests/ImportToPlanner.E2E.Tests/` (see `tests/README.md`).
- Aim for tests that cover the behaviour, not the implementation detail.
- See `docs/engineering-policies.md` for the full testing standard.

---

## What Not to Contribute

- **Changes to authentication or token handling** - this is a security-sensitive area. Please open an issue to discuss the change before writing any code.
- Large-scale refactors that go beyond the requested change - keep PRs focused.

---

## Licence

This project is licensed under the [MIT Licence](LICENSE). By submitting a pull request you confirm that your contribution is your own work and you agree it will be distributed under the same MIT licence. No formal CLA or DCO process is required.
