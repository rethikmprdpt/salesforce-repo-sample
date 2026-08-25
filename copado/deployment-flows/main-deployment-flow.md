# Main Deployment Flow

```
 Scratch Org (per User Story)
        │  Copado User Story commit + validate
        ▼
 nw-dev-integration ──────────────► nw-sit ──────────────► nw-uat ──────────────► nw-production
        │  static code analysis          │  static code analysis   │  full regression      │  change window only
        │  Apex/Jest tests                │  Apex/Jest tests         │  test suite            │  (see release-process.md)
        │  (config/pmd, .eslintrc.json)   │  + nw-integration-mocks  │  business UAT sign-off │
        │                                 │    deployed here only    │                        │
        ▲──────────────────────────────── back-promotion ───────────┴────────────────────────┘
```

## Stage gates

1. **Scratch → nw-dev-integration**: Copado User Story validate + promote. Static code
   analysis (`copado/quality-gates/static-code-analysis.md`) and the Apex/Jest test suite
   (`copado/quality-gates/test-coverage-gate.md`) must both pass.
2. **nw-dev-integration → nw-sit**: same gates, plus `nw-integration-mocks` is included in this
   promotion (and only this one) so QA can exercise the full order → provisioning → callback
   loop without a real OSS/BSS connection.
3. **nw-sit → nw-uat**: `nw-integration-mocks` is explicitly excluded from this promotion.
   Full regression test suite runs against `nw-uat`'s production-like data volume, followed by
   business/product sign-off.
4. **nw-uat → nw-production**: promotion only during a scheduled release window (see
   `docs/release-process.md`), requires a Copado release manager approval in addition to the
   automated gates.

## Back-promotion policy

Any change made directly in `nw-uat` or `nw-production` (a hotfix, an emergency config change)
**must** be captured as a User Story and back-promoted down through `nw-sit` and
`nw-dev-integration` before the next forward promotion, so lower environments never drift from
what's actually running above them. Copado's back-promotion flow is the same pipeline run in
reverse — it is not a separate, undocumented process.
