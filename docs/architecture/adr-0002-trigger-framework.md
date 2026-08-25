# ADR-0002: Classic Bulkified Trigger Handler, Not fflib Domain/Selector/Unit-of-Work

## Context

Every package needs consistent, bulk-safe trigger automation with a way to globally
disable/bypass automation per SObject, and a shared recursion guard so handlers don't need to
reinvent one. Enterprise Salesforce codebases commonly reach for a full fflib-style layered
architecture (Domain, Selector, Unit of Work, Application factory) for this.

## Decision

Use a single shared `TriggerHandler` abstract base class (`nw-core`) with one thin trigger per
object delegating to a `TriggerDispatcher.run(new <Object>TriggerHandler())` call. Each handler
overrides only the lifecycle methods it needs (`beforeInsert`, `afterUpdate`, etc.), checks a
`Trigger_Setting__mdt` kill switch automatically, and gets an opt-in `hasAlreadyProcessed(Id)`
recursion guard. No Domain layer, no Selector layer, no Unit of Work.

## Consequences

- Lower ceremony per package: a new object's automation is one trigger, one handler class, no
  accompanying Domain/Selector class pair to keep in sync.
- SOQL/DML bulkification discipline is still the handler author's responsibility per method,
  same as it would be with a Selector layer — this pattern doesn't remove that discipline, it
  just doesn't force an extra abstraction layer to enforce it.
- If a future package needs genuine cross-object transactional composition (e.g. "roll back
  this Case update if that Subscription update fails, as one unit"), a Unit-of-Work layer
  becomes worth adding *then* — not before there's a real caller that needs it. Revisit this
  decision if that need materializes; don't pre-build it speculatively.
