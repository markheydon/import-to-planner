# Import To Planner end-to-end tests

C# Playwright tests (`Microsoft.Playwright`) for a small set of browser journeys against a real Kestrel-hosted Web app. Feature behaviour is covered by unit and bUnit tests; Playwright does not replace those workflows in CI.

## Test coverage

| Test class | What it validates |
|------------|-------------------|
| `HomePageJourneyTests` | Commercial sign-in gate and self-host import workflow shell |
| `DemoWorkflowScreenshotCaptureTests` | Opt-in Hugo workflow screenshot capture (see `scripts/capture-demo-workflow-screenshots.sh`) |
| `ImportToPlannerWebApplicationFactoryTests` | E2E test host bootstrap and `/e2e/sign-in` redirect |

Tests start the web app in-process with test doubles. The factory sets `IMPORT_TO_PLANNER_ALLOW_E2E_TESTING=true` for the duration of each run.

## Prerequisites

- .NET 10 SDK only (no Node.js).
- PowerShell (`pwsh`) to run `playwright.ps1 install chromium` when browsers are not yet installed.
- **Dev container / Codespaces:** set `INSTALL_PLAYWRIGHT_E2E=1` in your host environment before creating the container to run [`.devcontainer/install-playwright-browsers.sh`](../../.devcontainer/install-playwright-browsers.sh) on post-create. Otherwise run that script manually when you need E2E locally.

## Local run

Build the E2E project once. Ordinary builds skip browser install by default (`SkipPlaywrightInstall=true` in the csproj). To install Chromium on build:

```bash
dotnet build tests/ImportToPlanner.E2E.Tests/ImportToPlanner.E2E.Tests.csproj -p:SkipPlaywrightInstall=false
```

Manual install (typical after upgrading `Microsoft.Playwright`):

```bash
dotnet build tests/ImportToPlanner.E2E.Tests/ImportToPlanner.E2E.Tests.csproj -p:SkipPlaywrightInstall=true
pwsh tests/ImportToPlanner.E2E.Tests/bin/Debug/net10.0/playwright.ps1 install chromium
```

On Linux, also install system dependencies:

```bash
pwsh tests/ImportToPlanner.E2E.Tests/bin/Debug/net10.0/playwright.ps1 install-deps chromium
```

Run E2E only:

```bash
dotnet test tests/ImportToPlanner.E2E.Tests/ImportToPlanner.E2E.Tests.csproj
```

Screenshot capture (optional, writes under `website/static/import-workflow/`):

```bash
./scripts/capture-demo-workflow-screenshots.sh
```

Requires `CAPTURE_DEMO_WORKFLOW_SCREENSHOTS=1` (the script sets this). See `docs/demo-mode.md`.

Solution-level test notes live in [`tests/README.md`](../README.md).