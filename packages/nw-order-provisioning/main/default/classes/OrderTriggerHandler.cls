public class OrderTriggerHandler extends TriggerHandler {

    protected override SObjectType getSObjectType() {
        return Order.SObjectType;
    }

    protected override void afterUpdate(Map<Id, SObject> oldMap) {
        for (SObject sObj : newRecords) {
            Order ord = (Order) sObj;
            Order oldOrd = (Order) oldMap.get(ord.Id);

            if (ord.Provisioning_Status__c == 'Submitted' && oldOrd.Provisioning_Status__c != 'Submitted') {
                System.enqueueJob(new ProvisioningSubmitQueueable(ord.Id));
            }
        }
    }
}
