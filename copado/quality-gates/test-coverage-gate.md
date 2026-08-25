# Test Coverage Gate

Salesforce's platform minimum for a production deployment is 75% aggregate Apex coverage.
NorthWave's Copado pipeline enforces a stricter **85%** org-wide minimum before a User Story can
promote past `nw-sit`, for two reasons:

1. The trigger-handler framework in `nw-core` is shared by every other package — an
   undertested handler failure mode doesn't stay contained to one package, it breaks
   automation across all of them.
2. Several packages carry asynchronous logic (Queueable, Batchable, Platform Event
   subscribers, `@RestResource` callbacks) that's easy to under-test because it doesn't fail
   loudly in a synchronous unit test the way a validation rule would. A higher bar forces
   squads to actually exercise those paths with `HttpCalloutMock`, `EventBus.publish` +
   `Test.getEventBus().deliver()`/`Test.stopTest()`, and `RestContext` fixtures rather than
   skipping them.

## Expectations

- Every new or modified Apex class ships a same-User-Story test class (see the User Story
  template's "Related Test Classes" field).
- Coverage is measured org-wide at each persistent-org promotion, not per-class — a single
  under-covered class can still block promotion even if its own package average looks fine.
- LWC Jest tests are not part of the Apex coverage percentage but are still a required gate:
  `npm run test:unit` must pass with zero failing tests before promotion.
