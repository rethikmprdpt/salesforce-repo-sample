# ADR-0003: Named Credential Callouts + Platform Events, Not Middleware/CDC

## Context

`nw-order-provisioning` needs to send provisioning requests to NorthWave's external OSS/BSS
system and receive asynchronous status updates back. Common alternatives considered: a
middleware layer (e.g. MuleSoft) brokering all traffic, or Change Data Capture (CDC) publishing
Salesforce record changes for an external subscriber to consume.

## Decision

Outbound: direct HTTP callouts from `OssBssCalloutService` via the `OSS_BSS_API` Named
Credential, with every attempt archived to `Integration_Log__c` regardless of outcome. Inbound:
a `Provisioning_Event__e` Platform Event, published either by the real OSS/BSS system's callback
integration user or (in `nw-sit` only) by `nw-integration-mocks`'
`MockOssBssCallbackResource`, consumed by `ProvisioningEventTriggerHandler`.

## Consequences

- No middleware hop for this integration means one fewer system to operate and monitor, at the
  cost of Salesforce Apex owning retry logic itself (`ProvisioningBatch`) rather than delegating
  it to a middleware platform's built-in retry/DLQ tooling. Acceptable at NorthWave's current
  integration volume; worth revisiting if OSS/BSS integration volume grows enough to justify a
  dedicated integration platform.
- CDC was rejected for the inbound direction because the OSS/BSS system is external to
  Salesforce — CDC publishes changes *from* Salesforce outward, it doesn't help an external
  system push status updates *in*. A Platform Event (or an inbound REST endpoint, which is what
  the demo mock uses) is the correct shape for that direction regardless of middleware choice.
- Because `nw-integration-mocks` is a separate package (ADR-0001) deployed only to `nw-sit`,
  this pattern can be fully exercised in QA without any dependency on the real external system's
  test environment being available or stable.
