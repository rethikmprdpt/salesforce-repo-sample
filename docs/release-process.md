# Release Process

## Cadence

- **`nw-dev-integration`**: continuous — any approved User Story promotes as soon as its gates
  pass.
- **`nw-sit`**: continuous, same-day promotion once a story is stable in `nw-dev-integration`.
- **`nw-uat`**: weekly promotion window (Monday mornings) batching everything that soaked in
  `nw-sit` for at least 2 business days. Batching at this stage — rather than continuous
  promotion — gives business stakeholders a stable, predictable target to test against instead
  of a constantly shifting one.
- **`nw-production`**: monthly release train, one scheduled weekend window per month, batching
  everything signed off in `nw-uat`. A Copado release manager approval is required in addition
  to the automated gates from `copado/deployment-flows/main-deployment-flow.md`.

## Emergency hotfix path

A production-impacting defect skips the monthly train: a User Story is opened targeting
`nw-production` directly (see the "Target Environment" field in
`copado/user-story-templates/user-story-template.md`), goes through an expedited review (same
static-analysis and coverage gates, no exceptions), and is back-promoted through `nw-uat` and
`nw-sit` immediately after — see the back-promotion policy in
`copado/deployment-flows/main-deployment-flow.md`. Hotfixes are the only case where a story
targets an environment other than `nw-dev-integration`.
