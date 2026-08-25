/**
 * Single, consistent entry point every trigger body calls:
 *   trigger AccountTrigger on Account (before insert, ...) {
 *       TriggerDispatcher.run(new AccountTriggerHandler());
 *   }
 * Exists as its own class (rather than calling handler.run() directly from the trigger) so the
 * dispatch entry point is uniform and easy to intercept/mock in tests.
 */
public without sharing class TriggerDispatcher {
    public static void run(TriggerHandler handler) {
        handler.run();
    }
}
