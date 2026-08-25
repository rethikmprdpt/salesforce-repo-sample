/**
 * Retries Provisioning_Request__c rows stuck in Sent (never acknowledged) or Failed, giving up
 * once Retry_Count__c passes MAX_RETRIES so a permanently-broken request doesn't loop forever.
 * Scheduled nightly via ProvisioningBatchScheduler.
 */
public without sharing class ProvisioningBatch implements Database.Batchable<SObject>, Database.AllowsCallouts {

    private static final Integer MAX_RETRIES = 5;
    private static final Integer STUCK_AFTER_MINUTES = 30;

    public Database.QueryLocator start(Database.BatchableContext context) {
        DateTime stuckSince = System.now().addMinutes(-STUCK_AFTER_MINUTES);
        return Database.getQueryLocator([
            SELECT Id, Retry_Count__c
            FROM Provisioning_Request__c
            WHERE Status__c IN ('Sent', 'Failed') AND Retry_Count__c < :MAX_RETRIES AND LastModifiedDate < :stuckSince
        ]);
    }

    public void execute(Database.BatchableContext context, List<Provisioning_Request__c> scope) {
        for (Provisioning_Request__c request : scope) {
            OssBssCalloutService.sendProvisioningRequest(request.Id);
        }

        List<Provisioning_Request__c> toIncrement = new List<Provisioning_Request__c>();
        for (Provisioning_Request__c request : scope) {
            toIncrement.add(new Provisioning_Request__c(Id = request.Id, Retry_Count__c = request.Retry_Count__c + 1));
        }
        update toIncrement;
    }

    public void finish(Database.BatchableContext context) {
    }
}
