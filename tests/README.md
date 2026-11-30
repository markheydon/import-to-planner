# Testing & Coverage

Quick reference for running tests and collecting coverage for Import To Planner.

Where tests live
----------------
- Application and infrastructure unit tests: `tests/ImportToPlanner.Tests/` (xUnit v3).
- Blazor component unit tests: `tests/ImportToPlanner.Web.Tests/` (bUnit + xUnit v3).
- Browser end-to-end tests: `tests/ImportToPlanner.E2E.Tests/` (C# Playwright + xUnit v3). See [`ImportToPlanner.E2E.Tests/README.md`](ImportToPlanner.E2E.Tests/README.md).

Run tests
---------
Run the solution tests (includes E2E when Chromium is installed locally):

```bash
dotnet test ImportToPlanner.slnx
```

CI runs unit and integration tests in `.github/workflows/ci.yml` and Playwright
journeys separately in `.github/workflows/ci-e2e.yml`.

Coverage (optional)
-------------------
Use `dotnet-coverage` to collect coverage reports locally:

```bash
dotnet tool install -g dotnet-coverage
dotnet-coverage collect -f cobertura -o coverage.cobertura.xml dotnet test ImportToPlanner.slnx
```

Repository testing standards
----------------------------
- Unit tests use **xUnit v3**, **NSubstitute** for interface doubles, and built-in
  `Assert` methods only.
- Blazor UI tests use **bUnit** as component unit tests; they are not end-to-end tests.
- **AppHost modelling and orchestration are not tested** in this repository.
- **Playwright** (C#) in `tests/ImportToPlanner.E2E.Tests/` covers a small set of
  high-value browser journeys. **Dev container / Codespaces:** Chromium is installed
  on container create via `.devcontainer/install-playwright-browsers.sh` (no Node.js).
  Elsewhere, install browsers once per machine after upgrading the `Microsoft.Playwright`
  package (details in [`ImportToPlanner.E2E.Tests/README.md`](ImportToPlanner.E2E.Tests/README.md)):

```bash
dotnet build tests/ImportToPlanner.E2E.Tests/ImportToPlanner.E2E.Tests.csproj -p:SkipPlaywrightInstall=true
pwsh tests/ImportToPlanner.E2E.Tests/bin/Debug/net10.0/playwright.ps1 install chromium
pwsh tests/ImportToPlanner.E2E.Tests/bin/Debug/net10.0/playwright.ps1 install-deps chromium
```
- Do not introduce FluentAssertions, AwesomeAssertions, Shouldly, Moq, NUnit, or MSTest.
- Test projects inherit `TreatWarningsAsErrors`; new test code must compile without
  warnings.

Repository testing notes
------------------------
- Use NSubstitute for thin interface doubles (for example, tenant context accessors,
  token acquisition, and configurable use-case boundaries).
- Keep handwritten stateful doubles when they model real behaviour (for example,
  in-memory stores, planner gateway graphs, or adapter subclasses).
- NSubstitute-backed helpers in `TestInfrastructure/` and `TestDoubles/` wrap
  `Substitute.For<T>()` with test-friendly configuration where needed.
- See `docs/engineering-policies.md` for mandatory testing standards and
  architecture evidence gates. The constitution states the stack-independent
  testability and quality rules; this repository's named checks and packages
  live in engineering policies.

Guidance and skills
-------------------
- Refer to the `csharp-xunit` and `dotnet-best-practices-repo` skills for test patterns
  and repository-aligned practices.
