/**
 * Suggested schedule (set up once per environment, e.g.
 * System.schedule('NorthWave Churn Scoring', '0 0 1 * * ?', new ChurnRiskScoringBatchScheduler())):
 * nightly at 01:00, ahead of nw-order-provisioning's ProvisioningBatch at 02:00.
 */
public without sharing class ChurnRiskScoringBatchScheduler implements Schedulable {
    public void execute(SchedulableContext context) {
        Database.executeBatch(new ChurnRiskScoringBatch(), 100);
    }
}
