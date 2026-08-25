# Org Strategy

See `copado/environments/environments.md` for the concrete org chain and squad-to-package
mapping. This document is the "why" behind it.

## Why a hybrid scratch-org + sandbox model

Pure scratch-org development (source-driven, disposable orgs for everything) works well for
`nw-core`, `nw-subscriber-account`, and the other custom packages — they're small enough to
fully define in metadata and don't depend on hard-to-reproduce org state. But two things push
NorthWave toward persistent sandboxes further down the pipeline instead of an all-scratch-org
model:

- **Field Service and Entitlement configuration** (`nw-care-field-service`) touches
  license-gated features and admin-configured settings (Business Hours, Entitlement Process
  activation) that don't always round-trip cleanly through scratch-org definition files. A
  persistent sandbox holds that configuration stably once it's set up once.
- **UAT needs realistic data volume and real user behavior** (queue assignments, sharing rules
  interacting with actual role hierarchies) that a fresh scratch org can't approximate no matter
  how good the seed data plan is.

So: scratch orgs for squad-level feature development (fast, disposable, one per User Story),
persistent sandboxes for everything from integration testing onward (stable, cumulative,
production-like).

## Why `nw-integration-mocks` stops at `nw-sit`

The mock OSS/BSS callback endpoint exists purely so QA can exercise the full
submit → acknowledge → status-update loop without a live connection to the real external
system. Promoting it further would mean **production carries test-only REST surface area** —
an unnecessary attack surface and a source of confusion for anyone reading the org's exposed
endpoints later. `nw-sit` is the only environment where both statements are true at once: QA
needs the loop to work, and the real OSS/BSS system either isn't reachable or isn't safe to hit
with test traffic from that environment.
