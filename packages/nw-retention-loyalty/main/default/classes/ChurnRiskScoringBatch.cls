/**
 * Nightly heuristic churn scorer over every Active Subscription__c. Simple, explainable
 * scoring (not ML): recent open-case volume, tenure, and price-vs-catalog. Upserts one
 * Churn_Risk_Score__c per subscription, then publishes one Churn_Score_Updated__e per
 * affected Account (average score across that account's subscriptions) in finish().
 * Scheduled nightly via ChurnRiskScoringBatchScheduler.
 */
public without sharing class ChurnRiskScoringBatch implements Database.Batchable<SObject>, Database.Stateful {

    private Set<Id> affectedAccountIds = new Set<Id>();

    public Database.QueryLocator start(Database.BatchableContext context) {
        return Database.getQueryLocator([
            SELECT Id, Account__c, Start_Date__c, Monthly_Price__c, Service_Plan__r.Monthly_Price__c
            FROM Subscription__c
            WHERE Status__c = 'Active'
        ]);
    }

    public void execute(Database.BatchableContext context, List<Subscription__c> scope) {
        Set<Id> subscriptionIds = new Set<Id>();
        for (Subscription__c sub : scope) {
            subscriptionIds.add(sub.Id);
        }

        Map<Id, Integer> openCaseCountBySubscription = getOpenCaseCounts(subscriptionIds);
        List<Churn_Risk_Score__c> scores = new List<Churn_Risk_Score__c>();

        for (Subscription__c sub : scope) {
            Integer openCases = openCaseCountBySubscription.containsKey(sub.Id) ? openCaseCountBySubscription.get(sub.Id) : 0;
            Integer tenureMonths = sub.Start_Date__c != null ? sub.Start_Date__c.monthsBetween(Date.today()) : 0;
            Boolean priceAboveCatalog = sub.Service_Plan__r != null
                && sub.Monthly_Price__c != null
                && sub.Service_Plan__r.Monthly_Price__c != null
                && sub.Monthly_Price__c > sub.Service_Plan__r.Monthly_Price__c;

            Integer score = 0;
            List<String> factors = new List<String>();

            if (openCases >= 2) {
                score += 40;
                factors.add(openCases + ' open cases in the last 30 days');
            } else if (openCases == 1) {
                score += 15;
                factors.add('1 open case in the last 30 days');
            }

            if (tenureMonths < 3) {
                score += 25;
                factors.add('subscription is less than 3 months old');
            }

            if (priceAboveCatalog) {
                score += 20;
                factors.add('plan price above the current catalog rate');
            }

            score = Math.min(score, 100);

            scores.add(new Churn_Risk_Score__c(
                Subscription__c = sub.Id,
                Score__c = score,
                Risk_Factors__c = factors.isEmpty() ? 'No elevated risk factors detected.' : String.join(factors, '; '),
                Calculated_Date__c = Date.today()
            ));

            if (sub.Account__c != null) {
                affectedAccountIds.add(sub.Account__c);
            }
        }

        upsertScores(scores, subscriptionIds);
    }

    public void finish(Database.BatchableContext context) {
        if (affectedAccountIds.isEmpty()) {
            return;
        }

        Map<Id, List<Decimal>> scoresByAccount = new Map<Id, List<Decimal>>();
        for (Churn_Risk_Score__c score : [
            SELECT Score__c, Subscription__r.Account__c
            FROM Churn_Risk_Score__c
            WHERE Subscription__r.Account__c IN :affectedAccountIds AND Calculated_Date__c = TODAY
        ]) {
            Id accountId = score.Subscription__r.Account__c;
            if (!scoresByAccount.containsKey(accountId)) {
                scoresByAccount.put(accountId, new List<Decimal>());
            }
            scoresByAccount.get(accountId).add(score.Score__c);
        }

        String jobId = context != null ? context.getJobId() : null;
        for (Id accountId : scoresByAccount.keySet()) {
            publishChurnScoreUpdated(accountId, average(scoresByAccount.get(accountId)), jobId);
        }
    }

    private Map<Id, Integer> getOpenCaseCounts(Set<Id> subscriptionIds) {
        Map<Id, Integer> counts = new Map<Id, Integer>();
        for (AggregateResult ar : [
            SELECT Impacted_Service__c subId, COUNT(Id) caseCount
            FROM Case
            WHERE Impacted_Service__c IN :subscriptionIds AND IsClosed = false AND CreatedDate = LAST_N_DAYS:30
            GROUP BY Impacted_Service__c
        ]) {
            counts.put((Id) ar.get('subId'), (Integer) ar.get('caseCount'));
        }
        return counts;
    }

    private void upsertScores(List<Churn_Risk_Score__c> scores, Set<Id> subscriptionIds) {
        Map<Id, Churn_Risk_Score__c> existingBySubscription = new Map<Id, Churn_Risk_Score__c>();
        for (Churn_Risk_Score__c existing : [SELECT Id, Subscription__c FROM Churn_Risk_Score__c WHERE Subscription__c IN :subscriptionIds]) {
            existingBySubscription.put(existing.Subscription__c, existing);
        }
        for (Churn_Risk_Score__c score : scores) {
            Churn_Risk_Score__c existing = existingBySubscription.get(score.Subscription__c);
            if (existing != null) {
                score.Id = existing.Id;
            }
        }
        upsert scores;
    }

    private Decimal average(List<Decimal> values) {
        if (values.isEmpty()) {
            return 0;
        }
        Decimal total = 0;
        for (Decimal value : values) {
            total += value;
        }
        return (total / values.size()).setScale(2);
    }

    private void publishChurnScoreUpdated(Id accountId, Decimal averageScore, String jobId) {
        Churn_Score_Updated__e event = new Churn_Score_Updated__e(
            Account_Id__c = accountId,
            Average_Score__c = averageScore,
            Batch_Job_Id__c = jobId
        );
        Database.SaveResult result = EventBus.publish(event);
        if (!result.isSuccess()) {
            for (Database.Error err : result.getErrors()) {
                ErrorLogger.log(err.getMessage(), 'ChurnRiskScoringBatch', 'Batch', jobId, 'Error');
            }
        }
    }
}
