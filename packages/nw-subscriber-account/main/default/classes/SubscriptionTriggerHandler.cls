public class SubscriptionTriggerHandler extends TriggerHandler {

    protected override SObjectType getSObjectType() {
        return Subscription__c.SObjectType;
    }

    protected override void beforeUpdate(Map<Id, SObject> oldMap) {
        for (SObject sObj : newRecords) {
            Subscription__c sub = (Subscription__c) sObj;
            Subscription__c oldSub = (Subscription__c) oldMap.get(sub.Id);

            if (sub.Status__c == 'Active' && oldSub.Status__c != 'Active' && sub.Start_Date__c == null) {
                sub.addError('Start Date is required before a Subscription can be activated.');
            }

            if (sub.Status__c == 'Cancelled' && oldSub.Status__c != 'Cancelled' && sub.End_Date__c == null) {
                sub.End_Date__c = Date.today();
            }
        }
    }
}
