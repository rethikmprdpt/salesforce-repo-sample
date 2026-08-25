# User Story Branching Convention

One Copado User Story = one feature branch = one pull request = one package.

## Branch naming

```
US-<story-number>-<short-kebab-description>
```

Examples: `US-24310-churn-score-batch-retry`, `US-24418-order-activation-flow`,
`US-24502-entitlement-sla-tuning`.

The story number matches the Copado User Story record's name, so anyone can go from a branch
name straight to the corresponding record (acceptance criteria, target environment, linked test
classes — see `user-story-template.md`) without asking.

## One package per User Story

A single User Story's committed metadata must map to exactly **one** package directory under
`packages/`. If a change genuinely spans two packages (e.g. a new lookup field in
`nw-care-field-service` referencing a new object in `nw-subscriber-account`), split it into two
User Stories with an explicit dependency noted on both records, landed in dependency order. This
keeps Copado's promotion granular — a single package can be promoted, rolled back, or held at a
gate without dragging unrelated packages along with it.

## Commit convention

Copado's User Story commit step pulls the metadata diff for you; the only manual discipline
required is keeping a story's branch scoped to its own package. Squads should still write
descriptive commit messages (why, not just what) since Copado surfaces commit history on the
User Story record for reviewers.
