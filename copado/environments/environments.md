# Environments

NorthWave Communications develops against a hybrid org model: short-lived **scratch orgs** for
day-to-day squad development, promoted by **Copado** through a fixed chain of **persistent
orgs**. Copado's pipeline/environment configuration itself lives in the Copado DevOps org, not
in this repository — this document is the human-readable source of truth for what that
configuration represents.

## Squads and scratch orgs

Four squads, matching the package breakdown, each spin up scratch orgs from
`config/project-scratch-def.json` for feature work:

| Squad | Owns |
|---|---|
| Platform/Core | `nw-core` |
| Subscriber & Account | `nw-subscriber-account` |
| Order & Provisioning | `nw-order-provisioning`, `nw-integration-mocks` |
| Care & Field Service | `nw-care-field-service` |
| Retention & Loyalty | `nw-retention-loyalty` |

A scratch org is created per User Story (or reused for a short string of related stories),
never long-lived — see `copado/user-story-templates/user-story-branching.md`.

## Persistent org chain

| Org | Alias | Type | Purpose |
|---|---|---|---|
| Dev Integration | `nw-dev-integration` | Developer/Partial-copy sandbox | First landing spot after a scratch org's changes are validated; where squads' work integrates with each other before QA. |
| System Integration Test | `nw-sit` | Partial-copy sandbox | QA/system integration testing. `nw-integration-mocks` is deployed here — and only here — so the full provisioning loop can be tested end-to-end without the real OSS/BSS system. |
| User Acceptance / Staging | `nw-uat` | Full-copy sandbox | Business sign-off against production-like data volume. `nw-integration-mocks` is **not** deployed here. |
| Production | `nw-production` | Production | Live org. Connected to the real OSS/BSS system via the `OSS_BSS_API` Named Credential. |

Promotion path: `nw-dev-integration` → `nw-sit` → `nw-uat` → `nw-production`. See
`copado/deployment-flows/main-deployment-flow.md` for what gates each step.
