/**
 * Platform Event triggers still expose Trigger.new, so this reuses nw-core's TriggerHandler
 * the same way a regular SObject trigger would (Platform Events only fire after insert).
 */
public class ProvisioningEventTriggerHandler extends TriggerHandler {

    protected override SObjectType getSObjectType() {
        return Provisioning_Event__e.SObjectType;
    }

    protected override void afterInsert() {
        Set<String> correlationIds = new Set<String>();
        for (SObject sObj : newRecords) {
            Provisioning_Event__e event = (Provisioning_Event__e) sObj;
            if (String.isNotBlank(event.Correlation_Id__c)) {
                correlationIds.add(event.Correlation_Id__c);
            }
        }
        if (correlationIds.isEmpty()) {
            return;
        }

        Map<String, Provisioning_Request__c> requestsByExternalId = new Map<String, Provisioning_Request__c>();
        for (Provisioning_Request__c request : [
            SELECT Id, External_Request_Id__c, Order__c
            FROM Provisioning_Request__c
            WHERE External_Request_Id__c IN :correlationIds
        ]) {
            requestsByExternalId.put(request.External_Request_Id__c, request);
        }

        List<OSS_Callback_Log__c> callbackLogs = new List<OSS_Callback_Log__c>();
        Map<Id, String> orderIdToNewStatus = new Map<Id, String>();

        for (SObject sObj : newRecords) {
            Provisioning_Event__e event = (Provisioning_Event__e) sObj;
            Provisioning_Request__c request = requestsByExternalId.get(event.Correlation_Id__c);

            callbackLogs.add(new OSS_Callback_Log__c(
                Provisioning_Request__c = request != null ? request.Id : null,
                Raw_Payload__c = JSON.serialize(event),
                Received_Date__c = System.now()
            ));

            Id orderId = request != null ? request.Order__c : (Id) (String.isNotBlank(event.Order_Id__c) ? event.Order_Id__c : null);
            if (orderId != null) {
                orderIdToNewStatus.put(orderId, event.New_Status__c);
            }
        }

        if (!callbackLogs.isEmpty()) {
            insert callbackLogs;
        }

        if (!orderIdToNewStatus.isEmpty()) {
            List<Order> ordersToUpdate = new List<Order>();
            for (Id orderId : orderIdToNewStatus.keySet()) {
                ordersToUpdate.add(new Order(Id = orderId, Provisioning_Status__c = orderIdToNewStatus.get(orderId)));
            }
            update ordersToUpdate;
        }
    }
}
