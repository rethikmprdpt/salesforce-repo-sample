/**
 * Defers ProvisioningService.submitProvisioningRequest off of the triggering DML transaction
 * so OrderTriggerHandler's afterUpdate never blocks on the outbound OSS/BSS callout.
 */
public without sharing class ProvisioningSubmitQueueable implements Queueable, Database.AllowsCallouts {

    private final Id orderId;

    public ProvisioningSubmitQueueable(Id orderId) {
        this.orderId = orderId;
    }

    public void execute(QueueableContext context) {
        try {
            ProvisioningService.submitProvisioningRequest(this.orderId);
        } catch (Exception ex) {
            ErrorLogger.log(ex, 'ProvisioningSubmitQueueable', 'Queueable', this.orderId);
        }
    }
}
