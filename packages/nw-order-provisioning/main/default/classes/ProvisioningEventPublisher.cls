public without sharing class ProvisioningEventPublisher {

    public static void publish(Id orderId, String newStatus, String correlationId) {
        Provisioning_Event__e event = new Provisioning_Event__e(
            Order_Id__c = orderId,
            New_Status__c = newStatus,
            Correlation_Id__c = correlationId
        );

        Database.SaveResult result = EventBus.publish(event);
        if (!result.isSuccess()) {
            for (Database.Error err : result.getErrors()) {
                ErrorLogger.log(err.getMessage(), 'ProvisioningEventPublisher', 'Queueable', correlationId, 'Error');
            }
        }
    }
}
