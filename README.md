# NorthWave Communications — Salesforce Platform Monorepo

Sample repository demonstrating how a large telecom company (fictional — "NorthWave
Communications") builds and maintains its Salesforce org: subscriber/plan management, order
provisioning against an external OSS/BSS system, customer care & field service, and a
retention/loyalty program, delivered as independently versioned SFDX unlocked packages and
promoted through **Copado**.

> This repo is a generated, illustrative sample. It is not connected to a real Salesforce org,
> Dev Hub, or Copado tenant — see [Verification](#verification) for what has and hasn't been
> executed against real platform tooling.

## Packages

| Package | Purpose |
|---|---|
| `packages/nw-core` | Trigger-handler framework, error/integration logging, feature-toggle custom metadata, shared test data factory. Every other package depends on this one. |
| `packages/nw-subscriber-account` | Subscriber/account/service-plan domain model (Account, Service Plan, Subscription, add-ons, billing-account link-out). |
| `packages/nw-order-provisioning` | Order capture and async provisioning integration to the external OSS/BSS system (callouts, Platform Events, retry batch). |
| `packages/nw-care-field-service` | Case management, Entitlements/SLA, and Field Service work orders for truck rolls. |
| `packages/nw-retention-loyalty` | Churn-risk scoring batch, retention offer/approval engine, loyalty tiers. |
| `packages/nw-integration-mocks` | Demo/test-only mock of the external OSS/BSS system's callback endpoint. **Never promoted to nw-production** — see `copado/deployment-flows/main-deployment-flow.md`. |

Dependency order matches the table above; see `sfdx-project.json` for the authoritative
`packageDirectories` dependency graph.

## Architecture conventions

- **Trigger framework** (`nw-core`): one thin trigger per object, delegating to
  `TriggerDispatcher.run(new <Object>TriggerHandler())`. `TriggerHandler` is the bulkified base
  class every handler extends; it checks `Trigger_Setting__mdt` before dispatching, so any
  object's automation can be switched off org-wide without a deployment.
- **Error handling**: `ErrorLogger.log(...)` writes to `Error_Log__c` and never throws, so a
  logging failure can't mask the original error. `Integration_Log__c` separately audits
  outbound/inbound integration payloads.
- **Testing**: `TestDataFactory` (in `nw-core`) is the shared builder used by every package's
  test classes. Callouts are tested with `HttpCalloutMock` implementations local to the
  package that owns the callout.
- No fflib-style domain/selector/unit-of-work layer is used — the object/package count doesn't
  warrant it yet. See `docs/architecture/adr-0002-trigger-framework.md`.

## DevOps: Copado

This org is developed and promoted with Copado, not raw CI YAML. Copado's own configuration
(pipelines, deployment flows, quality gates) lives in Copado's DevOps org, not as metadata in
this repo — what *is* representable in git is documented under `copado/`:

- `copado/environments/environments.md` — the persistent org chain and scratch-org squad model.
- `copado/deployment-flows/main-deployment-flow.md` — promotion path and back-promotion policy.
- `copado/user-story-templates/` — the `US-12345-short-desc` branch/User Story convention.
- `copado/quality-gates/` — static code analysis (PMD, `config/pmd/apex-ruleset.xml`) and Apex
  coverage gates enforced before a User Story promotes past `nw-sit`.

Narrative strategy docs (org strategy, branching, release process, ADRs) live under `docs/`.

## Local development

```
sf org create scratch -f config/project-scratch-def.json -a nw-dev --set-default
sf project deploy start
sf data tree import -p data/plans/subscriber-seed-plan.json
npm install
npm run test:unit
```

## Verification

No live Salesforce org or Dev Hub is available in the environment this repo was generated in.
Verification has been static: SFDX project/package-directory structure, cross-package field/
object reference consistency, and (where Node tooling is available) `npm run test:unit` for the
LWC Jest suites. Apex has not been compiled against a real org — review `docs/` and each
package's classes before deploying to a sandbox.
