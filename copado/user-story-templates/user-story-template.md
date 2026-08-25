# User Story Template

Fields carried on every Copado User Story record at NorthWave Communications:

| Field | Description |
|---|---|
| Title | Short summary, mirrors the branch's kebab-description. |
| Story Number | e.g. `US-24310` — matches the branch prefix. |
| Package | Exactly one of the six `nw-*` packages (see `user-story-branching.md`). |
| Target Environment | The first persistent org this story promotes into (always `nw-dev-integration` for new work; an existing hotfix story might target `nw-uat` or `nw-production` directly). |
| Acceptance Criteria | What "done" means, in testable terms. |
| Related Test Classes | The `@isTest` class(es) that cover this change — required before promotion past `nw-sit`. |
| Rollback Plan | How to undo this if it causes a production issue (usually: back-promote the prior version of the affected package; noted explicitly if a data migration makes rollback non-trivial). |
| Linked Dependencies | Other User Stories this one depends on or blocks, especially for cross-package changes (see the one-package-per-story rule). |
