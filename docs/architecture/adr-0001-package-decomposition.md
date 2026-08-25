# ADR-0001: Six Packages, Not One or Fifteen

## Context

The org needs to support four largely independent functional squads (Subscriber & Account,
Order & Provisioning, Care & Field Service, Retention & Loyalty) plus shared platform code,
without every squad's changes forcing every other squad's changes through the same promotion
gate at the same time.

## Decision

Split the org into six SFDX unlocked packages: `nw-core` (shared foundation), one package per
functional squad (`nw-subscriber-account`, `nw-order-provisioning`, `nw-care-field-service`,
`nw-retention-loyalty`), and one isolation package for demo/test-only integration doubles
(`nw-integration-mocks`). Dependency order: `nw-core` → `nw-subscriber-account` →
{`nw-order-provisioning`, `nw-care-field-service`} → `nw-retention-loyalty`, with
`nw-integration-mocks` depending on `nw-core` and `nw-order-provisioning`.

Not one package: a single monolithic package means every promotion carries every squad's
in-flight risk, and a single blocking test failure anywhere blocks everyone's release.

Not fifteen-plus packages (e.g. splitting each object or each LWC into its own package): at
NorthWave's current size, four functional squads map cleanly to four packages. Finer-grained
packages would multiply dependency-declaration overhead (`sfdx-project.json` package
dependencies, version pinning) without a corresponding team boundary to justify it.

## Consequences

- A change spanning two squads' packages must be split into two User Stories landed in
  dependency order (see `copado/user-story-templates/user-story-branching.md`) — mildly more
  process overhead for genuinely cross-cutting changes, which are intentionally rare.
- `nw-integration-mocks` as a separate package makes it possible to promote it to `nw-sit` and
  explicitly stop there, instead of relying on a manual "don't deploy this class" checklist item
  buried inside a larger package.
- If a fifth squad forms around a genuinely new functional area, the pattern (one package,
  declared dependencies on `nw-core` and whatever domain objects it needs) is meant to repeat
  cleanly rather than requiring a repo-wide restructure.
