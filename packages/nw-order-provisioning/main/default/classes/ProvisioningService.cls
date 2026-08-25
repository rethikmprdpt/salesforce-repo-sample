/**
 * Entry point for kicking off provisioning: builds and inserts a Provisioning_Request__c for
 * an Order, then hands it to OssBssCalloutService to actually send. Called asynchronously
 * (from a Queueable) so the triggering DML transaction never waits on the external callout.
 */
public without sharing class ProvisioningService {

    public static Id submitProvisioningRequest(Id orderId) {
        Order ord = [SELECT Id, OrderNumber, Related_Subscription__c, Requested_Install_Date__c FROM Order WHERE Id = :orderId LIMIT 1];

        Map<String, Object> payload = new Map<String, Object>{
            'orderId' => ord.Id,
            'orderNumber' => ord.OrderNumber,
            'subscriptionId' => ord.Related_Subscription__c,
            'requestedInstallDate' => ord.Requested_Install_Date__c
        };

        Provisioning_Request__c request = new Provisioning_Request__c(
            Order__c = ord.Id,
            Status__c = 'Queued',
            Payload__c = JSON.serialize(payload),
            Retry_Count__c = 0
        );
        insert request;

        OssBssCalloutService.sendProvisioningRequest(request.Id);
        return request.Id;
    }
}
