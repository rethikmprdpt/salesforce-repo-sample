/**
 * Suggested schedule (set up in nw-production via Setup > Scheduled Jobs, or
 * System.schedule('NorthWave Provisioning Retry', '0 0 2 * * ?', new ProvisioningBatchScheduler())
 * run once per environment by an admin/Copado post-deploy step): nightly at 02:00.
 */
public without sharing class ProvisioningBatchScheduler implements Schedulable {
    public void execute(SchedulableContext context) {
        Database.executeBatch(new ProvisioningBatch(), 50);
    }
}
