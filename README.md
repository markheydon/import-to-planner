# Import To Planner

[![CI](https://github.com/markheydon/import-to-planner/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/markheydon/import-to-planner/actions/workflows/ci.yml)
[![Staging Deploy](https://github.com/markheydon/import-to-planner/actions/workflows/deploy-staging.yml/badge.svg?branch=main)](https://github.com/markheydon/import-to-planner/actions/workflows/deploy-staging.yml)
![.NET 10](https://img.shields.io/badge/.NET-10.0-512BD4)
![Licence MIT](https://img.shields.io/badge/Licence-MIT-green)

Import To Planner is a single-purpose Blazor application for importing CSV task lists into Microsoft Planner through a safe, operator-led workflow.

Quick links:

- Public docs: https://docs.importplanner.app
- Contributor guide: [CONTRIBUTING.md](CONTRIBUTING.md)
- Developer quick-start: [docs/developer-quickstart.md](docs/developer-quickstart.md)
- Public site (Hugo): `./scripts/invoke-hugo-site.sh build` - see [docs/developer-quickstart.md](docs/developer-quickstart.md)
- Architecture and governance: [.specify/memory/constitution.md](.specify/memory/constitution.md)

## Project Name and Description

Import To Planner converts CSV task lists into Planner tasks using a controlled workflow that separates validation, preview, and execution.

Primary purpose:

- Provide a controlled CSV-to-Planner import workflow with validation, preview, and explicit execution confirmation.
- Support hosted and self-hosted authority configurations through `AzureAd:HomeTenantId` while keeping one Graph-backed runtime path.
- Preserve self-hosting as a permanent supported delivery mode even when hosted or commercial capabilities are added.

The workflow preserves operational safeguards:

1. Select container.
2. Select plan.
3. Upload CSV and import options.
4. Validate and preview.
5. Confirm execution and review results.

The app has one supported runtime path:

- Microsoft Graph planner operations with table-backed tenant metadata and blob-backed Data Protection persistence.
- Authentication remains authority-driven through `AzureAd:HomeTenantId` (`multiple` or a specific tenant value).

## Documentation

Public end-user documentation is published at https://docs.importplanner.app.

The site covers onboarding, CSV format, import workflow, troubleshooting, FAQ, privacy and security, plus secondary self-hosted guidance.

Repository policy keeps self-hosting as a first-class supported path. Hosted or commercial features are expected to be additive rather than prerequisites for running the software from your own tenant and infrastructure.

Documentation split:

- `website/content/`: public end-user and operator pages (Hugo; deploys on release tags)
- `docs/`: internal contributor, engineering, and operational guidance - see [docs/README.md](docs/README.md)
- `specs/`: Spec Kit feature specifications, plans, tasks, and contracts

## Key Features

Core import workflow (validation, preview, execution, reporting):

- Row-level and file-level CSV validation before write actions.
- Dry-run preview separated from execution.
- Explicit confirm-and-execute flow with stale-preview protection (request and planner-state fingerprints).
- Existing-task matching by task name (`already exists` outcome).
- Partial-success execution handling with a single retry for transient row failures.
- Execution reporting for created items, skipped or reused items, manual actions, and errors.
- Searchable container and plan selectors for larger tenants.
- Stepped import wizard with clearer step-state guidance and CSV field expectations.

CSV and import ergonomics:

- Delimiter detection and UTF-8 BOM handling ([specs/012-csv-delimiter-bom/spec.md](specs/012-csv-delimiter-bom/spec.md)).
- Optional due dates from CSV ([specs/013-import-due-dates/spec.md](specs/013-import-due-dates/spec.md)).
- Optional assignees from CSV ([specs/014-import-assignees/spec.md](specs/014-import-assignees/spec.md)).
- Sample CSV downloads, column aliases, and remembered mapping layouts ([specs/015-csv-column-mapping/spec.md](specs/015-csv-column-mapping/spec.md)).
- Download execution report as CSV for offline reconciliation ([specs/016-download-execution-report/spec.md](specs/016-download-execution-report/spec.md)).

Hosting, product surface, and commercial (optional):

- Hosted multi-tenant support alongside self-hosted single-tenant deployments ([specs/004-add-multitenant-hosting/spec.md](specs/004-add-multitenant-hosting/spec.md)).
- Public Hugo product site and in-app release version / about surface ([specs/017-public-hugo-website/spec.md](specs/017-public-hugo-website/spec.md), [specs/018-in-app-about-version/spec.md](specs/018-in-app-about-version/spec.md)).
- Optional commercial account mode with profile lifecycle, credit ledger, complimentary tenant allowances, and profile credits activity ([specs/008-commercial-user-accounts/spec.md](specs/008-commercial-user-accounts/spec.md), [specs/009-in-process-commercial/spec.md](specs/009-in-process-commercial/spec.md), [specs/011-commercial-credit-ledger/spec.md](specs/011-commercial-credit-ledger/spec.md), [specs/019-complimentary-tenant-credits/spec.md](specs/019-complimentary-tenant-credits/spec.md), [specs/020-profile-credits-ledger/spec.md](specs/020-profile-credits-ledger/spec.md)).

Foundation and quality:

- Clean Architecture layering and explicit use-case boundaries ([specs/003-align-clean-architecture/spec.md](specs/003-align-clean-architecture/spec.md)).
- UI/UX stepped workflow redesign ([specs/002-ui-ux-redesign/spec.md](specs/002-ui-ux-redesign/spec.md)).
- Regression coverage for startup validation, authority handling, and single-path planner registration.

Primary feature sources:

- [specs/001-import-planner-csv/spec.md](specs/001-import-planner-csv/spec.md)
- [specs/001-import-planner-csv/contracts/import-workflow-contract.md](specs/001-import-planner-csv/contracts/import-workflow-contract.md)
- [specs/010-wizard-stepper-layout/spec.md](specs/010-wizard-stepper-layout/spec.md)
- [specs/005-simplify-graph-path/spec.md](specs/005-simplify-graph-path/spec.md)
- [specs/006-refine-import-guidance/spec.md](specs/006-refine-import-guidance/spec.md)
- [specs/007-end-user-docs-site/spec.md](specs/007-end-user-docs-site/spec.md)

## Technology Stack

- Platform and language:
  - .NET SDK 10.0.300 ([global.json](global.json))
  - C# 14
  - ASP.NET Core Blazor Web App (`net10.0`)
- UI:
  - MudBlazor 9.11.0
- Core libraries:
  - CsvHelper 33.1.0
  - Microsoft.Graph 6.8.0
  - Microsoft.Kiota.Abstractions 2.1.2
  - Microsoft.Identity.Web 4.16.0
  - Microsoft.Identity.Web.UI 4.16.0
- Hosting and observability:
  - Aspire AppHost SDK 13.6.1
  - OpenTelemetry 1.19.x packages
  - Shared service defaults for resilience and telemetry
- Testing:
  - xUnit v3 4.0.2
  - NSubstitute 6.2.0
  - bUnit 2.11.3
  - Microsoft.NET.Test.Sdk 18.10.1
  - Microsoft.Playwright 1.63.0 (browser E2E journeys)

Primary version sources:

- [global.json](global.json)
- [Directory.Packages.props](Directory.Packages.props)
- [ImportToPlanner.slnx](ImportToPlanner.slnx)
- [src/ImportToPlanner.AppHost/ImportToPlanner.AppHost.csproj](src/ImportToPlanner.AppHost/ImportToPlanner.AppHost.csproj)

## Project Architecture

The solution follows layered Clean Architecture. Domain and Application own policy; Infrastructure and Commercial provide adapters; Web owns presentation and workflow state.

```mermaid
flowchart LR
    Web[ImportToPlanner.Web\nBlazor UI, presenters, workflow] --> App[ImportToPlanner.Application\nUse cases and contracts]
    Infra[ImportToPlanner.Infrastructure.Graph\nCSV parser and Graph gateways] --> App
    Commercial[ImportToPlanner.Commercial\nHosted commercial accounts and credits] --> App
    App --> Domain[ImportToPlanner.Domain\nBusiness concepts]
    Web --> Defaults[ImportToPlanner.ServiceDefaults\nTelemetry and resilience]
    AppHost[ImportToPlanner.AppHost\nAspire orchestration] --> Web
```

Projects in solution:

- `src/ImportToPlanner.Domain`: domain entities and business concepts.
- `src/ImportToPlanner.Application`: use-case orchestration and boundary contracts.
- `src/ImportToPlanner.Infrastructure.Graph`: CSV parsing and planner gateway implementations.
- `src/ImportToPlanner.Commercial`: commercial account persistence, credit ledger, and related adapters (hosted mode).
- `src/ImportToPlanner.Web`: Blazor UI, authentication entry behaviour, and stepped workflow.
- `src/ImportToPlanner.ServiceDefaults`: shared service defaults for resilience and telemetry.
- `src/ImportToPlanner.AppHost`: Aspire AppHost for local and deployment-oriented orchestration.

Architecture and governance references:

- [.specify/memory/constitution.md](.specify/memory/constitution.md)
- [AGENTS.md](AGENTS.md)
- [docs/engineering-policies.md](docs/engineering-policies.md)

## Getting Started

### Deployment modes

- Self-hosted single-tenant mode: recommended when you want to run the app for your own organisation.
- Hosted shared multi-tenant mode: supported for shared-service deployments across approved work or school tenants.

Self-hosting remains a permanent supported delivery path for this repository.

### Commercial mode notes

- Commercial mode is controlled by `Features:CommercialMode:Enabled`.
- When enabled, the app shows a commercial sign-in gate for signed-out visitors and creates an account keyed by `TenantId` + `UserId` on first sign-in.
- Profile management is available at `/profile`, including delete and restore behaviour during the retention period and credits activity when the ledger is enabled.
- When commercial mode is disabled, self-hosted sign-in behaviour remains unchanged and commercial persistence is bypassed.
- Product contract for credits and usage: [docs/credits-billing-usage-model.md](docs/credits-billing-usage-model.md).
- Local commercial mode, credits ledger, and Stripe Sandbox testing via Aspire AppHost: [docs/developer-quickstart.md](docs/developer-quickstart.md#credits-and-stripe-commercial-mode-on).

### Choose your path

- Run with `AzureAd:HomeTenantId=multiple` when you need shared-organisations authority behaviour.
- Run with `AzureAd:HomeTenantId=<tenant-id-or-domain>` when you need single-tenant authority behaviour.
- Use Aspire for both paths so storage wiring remains consistent with production.

Recommended Entra setup:

- Hosted shared mode: use a dedicated multitenant app registration, set `AzureAd:TenantId` to the registration's home tenant, and set `AzureAd:HomeTenantId=multiple`.
- Self-hosted mode: use a tenant-owned single-tenant app registration, set `AzureAd:TenantId` to that registration tenant, and set `AzureAd:HomeTenantId` to that same tenant.
- Do not treat the Azure deployment tenant ID as the hosted runtime authority toggle. Runtime authority is controlled by `AzureAd:HomeTenantId`.

For the full internal setup guide, including the recommended separate-registration strategy and troubleshooting for the "Selected user account does not exist in tenant" error, see [docs/entra-app-registration-setup.md](docs/entra-app-registration-setup.md).

### Prerequisites

- .NET 10 SDK.
- Microsoft 365 account with Planner access (when testing real Graph calls).
- Entra ID app registration with required delegated permissions (when testing auth or Graph).
- Local configuration for `AzureAd` and Graph settings.
- Container runtime for local Azurite emulation when using Aspire.
- Optional local tooling:
  - Aspire CLI for developer workflows and local orchestration.
  - Node.js (LTS) for local JavaScript syntax checks used in CI.
  - GitHub CLI for issue and pull request workflows.

If you prefer a containerised setup, GitHub Codespaces is supported through `.devcontainer/devcontainer.json`. Playwright Chromium for E2E tests is optional: set `INSTALL_PLAYWRIGHT_E2E=1` before creating the container, or run `.devcontainer/install-playwright-browsers.sh` later (see [tests/ImportToPlanner.E2E.Tests/README.md](tests/ImportToPlanner.E2E.Tests/README.md) and [CONTRIBUTING.md](CONTRIBUTING.md)).

### Restore, format, build, test

```bash
bash scripts/verify-no-em-dash.sh
dotnet restore ImportToPlanner.slnx
dotnet format ImportToPlanner.slnx --no-restore --verify-no-changes --verbosity minimal
dotnet build ImportToPlanner.slnx
dotnet test ImportToPlanner.slnx
git ls-files '*.js' | xargs -n1 node --check
```

### First run in VS Code

The repository includes ready-made Aspire launch profiles in [.vscode/launch.json](.vscode/launch.json):

- `Aspire: Run (Single Tenant - In Memory)` - recommended first run for contributors and local evaluation.
- `Aspire: Run (Single Tenant + Graph)` - self-hosted single-tenant sign-in and real Planner calls.
- `Aspire: Run (Multi Tenant + Hosted Storage)` - hosted shared multi-tenant verification with local hosted-storage emulation.

The first profile is deliberately ordered first so a new VS Code user lands on the simplest path. Profile names are historical labels; all supported paths now use Graph plus storage-backed services.

If you prefer the CLI, run the baseline validation commands above and then start the AppHost with `aspire run`.

### Run locally without Aspire

Aspire is the recommended path because it wires `storage`, `blobs`, and `tables` automatically. If you need to run the Web project directly, provide equivalent connection settings and AzureAd secrets first:

```bash
dotnet user-secrets set "AzureAd:TenantId" "<app-registration-tenant-id-or-domain>" --project src/ImportToPlanner.Web
dotnet user-secrets set "AzureAd:HomeTenantId" "multiple" --project src/ImportToPlanner.Web
dotnet user-secrets set "AzureAd:ClientId" "<client-id>" --project src/ImportToPlanner.Web
dotnet run --project src/ImportToPlanner.Web/ImportToPlanner.Web.csproj
```

Expected behaviour:

- Unauthenticated users are challenged through Microsoft Identity.
- Planner data comes from Microsoft Graph.
- Storage-backed services use the configured connection settings.

### Run with a specific tenant authority

Use this path when you want sign-in constrained to one tenant:

```bash
dotnet user-secrets set "AzureAd:TenantId" "<tenant-id-or-domain>" --project src/ImportToPlanner.Web
dotnet user-secrets set "AzureAd:HomeTenantId" "<tenant-id-or-domain>" --project src/ImportToPlanner.Web
dotnet run --project src/ImportToPlanner.Web/ImportToPlanner.Web.csproj
```

Use a tenant-owned single-tenant app registration for this path. Keep the redirect URI aligned with the app origin you are running, always ending with `/signin-oidc`, and grant the delegated Graph permissions listed in `src/ImportToPlanner.Web/appsettings.json`.

Expected behaviour:

- Unauthenticated sessions are redirected to sign-in.
- Container and plan data are loaded from Microsoft Graph.
- Sign-in remains single-tenant.

See [src/ImportToPlanner.Web/appsettings.json](src/ImportToPlanner.Web/appsettings.json) for the full configuration shape, including `AzureAd`, certificate, and Graph scope placeholders, and see [docs/microsoft-graph-guidelines.md](docs/microsoft-graph-guidelines.md) for implementation guidance.

### Use Aspire for development workflows

Aspire is the recommended developer path because the AppHost and launch profiles keep authority and storage wiring explicit and consistent.

```bash
aspire start --isolated
aspire describe
aspire logs web
aspire stop
```

Notes:

- The AppHost always starts `storage`, `blobs`, and `web`; `tables` and `paid-credit-expiry` are added only when AppHost parameter `enableCommercialMode` is true at startup (see [docs/developer-quickstart.md](docs/developer-quickstart.md)).
- A container runtime is needed for local Azurite emulation.
- For deeper developer guidance, see [docs/developer-quickstart.md](docs/developer-quickstart.md).

## Project Structure

```text
src/
  ImportToPlanner.Application/
  ImportToPlanner.Commercial/
  ImportToPlanner.Domain/
  ImportToPlanner.Infrastructure.Graph/
  ImportToPlanner.ServiceDefaults/
  ImportToPlanner.Web/
  ImportToPlanner.AppHost/
tests/
  ImportToPlanner.Tests/
  ImportToPlanner.Web.Tests/
  ImportToPlanner.E2E.Tests/
docs/
website/
specs/
ImportToPlanner.slnx
```

Repository areas:

- `src/`: production projects.
- `tests/`: unit, integration-style, Blazor component, and Playwright E2E tests.
- `docs/`: internal engineering guidance.
- `website/`: Hugo public site source (`website/content/`).
- `specs/`: Spec Kit artefacts (specs, plans, tasks, quickstarts, contracts).
- `plan/`: pull request titles, labels, and review metadata ([plan/PULL_REQUEST_POLICY.md](plan/PULL_REQUEST_POLICY.md)).

## Development Workflow

This repository uses specification-led delivery and explicit governance:

- Feature requirements, plans, and tasks live in `specs/`.
- Repository-wide agent policy and skill delegation are in [AGENTS.md](AGENTS.md).
- Architecture governance is in [.specify/memory/constitution.md](.specify/memory/constitution.md).
- Operational policies are in [docs/engineering-policies.md](docs/engineering-policies.md).

Contribution flow summary:

1. Branch from `main`.
2. Keep the change focused to one logical concern.
3. Preserve linear history (rebase or squash; no merge commits).
4. Keep CI green before requesting review.
5. Update tests and relevant docs with behaviour or setup changes.

See [CONTRIBUTING.md](CONTRIBUTING.md) for full pull request and review-thread guidance.

## Coding Standards

Key standards:

- Use UK English in user-facing and contributor-facing wording.
- Preserve dependency direction and layer boundaries across Web, Application, Domain, Infrastructure, and Commercial.
- Keep provider-specific concepts (Graph, Kiota, transport details) in adapter layers.
- Prefer MudBlazor components and parameters before custom CSS or HTML workarounds.
- Use async end-to-end for I/O and avoid blocking calls.
- Avoid exposing secrets, certificate values, or tenant-sensitive identifiers.
- Run `bash scripts/verify-no-em-dash.sh` and `dotnet format ImportToPlanner.slnx --no-restore --verify-no-changes --verbosity minimal` before finalising doc and code changes (CI enforces both).

Standards references:

- [AGENTS.md](AGENTS.md)
- [.specify/memory/constitution.md](.specify/memory/constitution.md)
- [docs/engineering-policies.md](docs/engineering-policies.md)
- [.agents/skills/mudblazor/SKILL.md](.agents/skills/mudblazor/SKILL.md) (Blazor UI)
- [docs/microsoft-graph-guidelines.md](docs/microsoft-graph-guidelines.md)

## Testing

Test projects:

- `tests/ImportToPlanner.Tests`: application, infrastructure, and architecture compliance tests.
- `tests/ImportToPlanner.Web.Tests`: Blazor UI and workflow tests (bUnit).
- `tests/ImportToPlanner.E2E.Tests`: high-value browser journeys (Playwright).

Run all tests:

```bash
dotnet test ImportToPlanner.slnx
```

CI runs unit and integration tests in `.github/workflows/ci.yml` and Playwright journeys separately in `.github/workflows/ci-e2e.yml`.

Collect coverage locally:

```bash
dotnet tool install -g dotnet-coverage
dotnet-coverage collect -f cobertura -o coverage.cobertura.xml dotnet test ImportToPlanner.slnx
```

Testing expectations include regression coverage for changed behaviour, startup validation, and authority-specific auth handling. See [tests/README.md](tests/README.md) and [docs/engineering-policies.md](docs/engineering-policies.md). Architecture rules that tests must satisfy live in [.specify/memory/constitution.md](.specify/memory/constitution.md).

## Contributing

Contributions are welcome, but scope remains intentionally focused.

- Read [CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request.
- Follow [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
- Keep pull requests small and focused.
- Ensure CI checks pass before requesting review.
- Reply to review comments in-thread.
- Update contributor setup docs when development behaviour changes.

Recommended contributor flow:

1. Create a branch from `main`.
2. Run em dash verification, restore, format, build, test, and JavaScript syntax checks locally.
3. Make the smallest change that satisfies the requirement.
4. Update tests and documentation alongside behaviour changes.
5. Open a PR targeting `main` with a clear explanation of what changed and why.

## Further Reading

- [docs/README.md](docs/README.md)
- [specs/001-import-planner-csv/quickstart.md](specs/001-import-planner-csv/quickstart.md)
- [specs/002-ui-ux-redesign/quickstart.md](specs/002-ui-ux-redesign/quickstart.md)
- [specs/003-align-clean-architecture/quickstart.md](specs/003-align-clean-architecture/quickstart.md)
- [specs/004-add-multitenant-hosting/quickstart.md](specs/004-add-multitenant-hosting/quickstart.md)
- [docs/microsoft-graph-guidelines.md](docs/microsoft-graph-guidelines.md)
- [docs/aspire-production-readiness.md](docs/aspire-production-readiness.md)
- [docs/roadmap-and-limitations.md](docs/roadmap-and-limitations.md)
- [tests/README.md](tests/README.md)

## Licence

This project is licensed under the [MIT Licence](LICENSE).
