# Engineering documentation

This folder contains **internal engineering guidance only**. It is not published to the
public product site at `https://docs.importplanner.app`.

End-user guides live in `website/content/` and deploy via Hugo on SemVer tags. See
`docs/release-runbook.md` for publication workflow.

## Start here

- [Developer quick-start](developer-quickstart.md) - Aspire AppHost, commercial mode, Stripe Sandbox, helper scripts
- [Engineering policies](engineering-policies.md) - testing, formatting, and delivery standards
- [Microsoft Graph guidelines](microsoft-graph-guidelines.md) - Graph adapter conventions
- [Demonstration mode](demo-mode.md) - operator allowlist and synthetic import journeys
- [Release runbook](release-runbook.md) - public site tags, terms publication record, and SC-001 review

## Repository governance (contributors)

Product intent and delivery rules outside this folder:

- [GOALS.md](../GOALS.md) and [SCOPE.md](../SCOPE.md) - what the project optimises for and what it excludes
- [CONVENTIONS.md](../CONVENTIONS.md) - language, layers, testing, and documentation conventions (including em dash policy)
- [AGENTS.md](../AGENTS.md) - agent and contributor automation policy
- [plan/PULL_REQUEST_POLICY.md](../plan/PULL_REQUEST_POLICY.md) and [plan/LABEL_STRATEGY.md](../plan/LABEL_STRATEGY.md) - pull request titles and labels
- [CONTRIBUTING.md](../CONTRIBUTING.md) - fork workflow, local validation baseline, and review comment handling