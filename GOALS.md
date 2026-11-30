# Goals

**Project:** Import To Planner
**Owner:** markheydon
**Last updated:** 2026-11-30

---

## Why this exists

Operators need a safe, reviewable path to move CSV task lists into Microsoft Planner without bypassing validation, preview, or tenant-scoped safeguards.

---

## Goals for v1.0

- **G1:** Deliver a single-purpose Blazor app for CSV-to-Planner import with explicit confirmation before execution.
- **G2:** Support hosted and self-hosted deployments with one Graph-backed runtime path.
- **G3:** Publish clear public documentation at https://docs.importplanner.app.

---

## Success looks like

- Contributors can run, test, and validate changes with documented baselines (format, build, test).
- Operators can complete the import workflow without surprises (container/plan selection, preview, credits where applicable).
- Architecture compliance tests stay green on `main`.

---

## Kill criteria

- Abandoning self-hosted viability or duplicating business rules in UI or infrastructure layers.
- Merging changes that break the dependency rule (Domain inward-only).

---

## What this is NOT for

(See also: [SCOPE.md](SCOPE.md))

- General project management or non-Planner task systems.
- Bulk migration tooling without operator review steps.

---

## Revision history

| Date | Change | Reason |
|---|---|---|
| 2026-03-23 | Initial goals from product README | Template asset sync |
| 2026-11-30 | Cross-linked governance docs in `docs/README.md` | Developer asset refresh PR |