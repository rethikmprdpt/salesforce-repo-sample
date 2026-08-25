# Branching Strategy

The branch-naming and one-package-per-story rules live in
`copado/user-story-templates/user-story-branching.md` — this page only covers what that
convention buys us and how it interacts with the deployment flow.

## Why one package per branch/story

Six independently versioned packages only pay off if promotions can actually happen
independently. A branch that touches both `nw-subscriber-account` and `nw-retention-loyalty`
metadata forces those two packages to promote together, which defeats the point of splitting
them in the first place (see `docs/architecture/adr-0001-package-decomposition.md`). Keeping
branches package-scoped means a risky Retention & Loyalty change can sit at `nw-sit` for extra
soak time without blocking an unrelated, already-approved Subscriber & Account fix from
reaching `nw-production`.

## Trunk relationship

Each package directory's "trunk" is implicitly whatever is currently deployed to
`nw-dev-integration` for that package — there is no long-lived `develop` branch per package.
Feature branches are cut from the last-known-good state of `nw-dev-integration` and merged back
into it via Copado's User Story promotion, not a manual `git merge`.
