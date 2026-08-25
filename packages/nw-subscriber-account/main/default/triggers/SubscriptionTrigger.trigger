trigger SubscriptionTrigger on Subscription__c (before insert, before update, after insert, after update) {
    TriggerDispatcher.run(new SubscriptionTriggerHandler());
}
