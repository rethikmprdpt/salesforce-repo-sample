# Static Code Analysis Gate

Copado's Static Code Analysis step runs on every promotion out of a scratch org and again at
each persistent-org promotion boundary.

## Apex

PMD runs against `packages/**/classes` and `packages/**/triggers` using
`config/pmd/apex-ruleset.xml`, which extends PMD's standard Apex rule categories:
`bestpractices`, `design`, `errorprone`, `performance`, and `security`, with two tunings:
`ApexUnitTestClassShouldHaveRunAs` and `ExcessivePublicCount` are excluded (too noisy for this
codebase's size), and `CyclomaticComplexity` thresholds are raised slightly
(`classReportLevel=40`, `methodReportLevel=15`) to match how the trigger-handler pattern
concentrates branching in handler classes.

## Lightning Web Components

ESLint runs against `packages/**/lwc/**/*.js` using the root `.eslintrc.json`
(`@salesforce/eslint-config-lwc/recommended`, with a `jest` override for `__tests__/**`). A
stricter opt-in ruleset is available at `config/eslint/lwc-strict.eslintrc.json` for squads that
want it, but it is not enforced repo-wide.

## Blocking threshold

Any **Priority 1** finding (PMD) or **error**-severity finding (ESLint) blocks promotion past
`nw-sit`. Lower-severity findings are surfaced on the User Story record as warnings but do not
block.
