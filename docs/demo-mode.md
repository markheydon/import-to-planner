# Demonstration mode (operators)

Demonstration mode lets allowlisted operators walk the import workflow with **synthetic**
data for documentation screenshots. It is available on hosted and self-hosted deployments.

## Configuration

Set these keys in environment variables, .NET user secrets, or deployment-specific settings.
Committed `appsettings.json` ships **empty** allowlists and safe defaults only.

| Key | Purpose |
| --- | --- |
| `DemoMode:DemoControlsEnabled` | When `false` (production default), no user sees the toggle. |
| `DemoMode:OperatorAllowlist` | Entra object IDs and/or normalised operator UPNs permitted to use demo controls. |

Example (user secrets on a staging machine):

```json
{
  "DemoMode": {
    "DemoControlsEnabled": true,
    "OperatorAllowlist": [
      "00000000-0000-0000-0000-000000000099",
      "author@contoso.com"
    ]
  }
}
```

Microsoft 365 tenant administrator roles **do not** grant demo access by themselves.

## Behaviour

- Demo mode is **off** at sign-in for every user.
- Allowlisted operators may toggle demo on; it stays on until toggled off or sign-out.
- While active, import steps use in-memory fixtures only - no Microsoft Graph and no real CSV
  parsing for import steps.
- Use non-production environments for screenshot capture.

## UI

Authenticated operators who pass the allowlist see a **Demonstration mode** switch in the
application footer. A persistent warning banner appears while demo is active.

## Public site workflow screenshots

Published step images are deferred until capture follows the same journey as the user
guide. That follow-on is tracked in GitHub issue 164. Do not commit copies of a single
screenshot under several step names.

When images are ready:

```bash
./scripts/capture-demo-workflow-screenshots.sh
```

The script runs an opt-in Playwright capture test (`CAPTURE_DEMO_WORKFLOW_SCREENSHOTS=1`),
writes PNG files to `website/static/import-workflow/`, then runs
`scripts/verify-import-workflow-screenshots.sh --require`. That check fails if any two
files are byte-identical or if one of the five step files is missing. Hugo validation
runs the same script without `--require`, so an empty folder is allowed and identical
files are not. Requires Chromium for Playwright (see `tests/README.md`). Dev container
and Codespaces workspaces install Chromium on create; run the capture script to refresh
browsers or images when needed.
