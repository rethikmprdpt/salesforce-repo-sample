@isTest
private class ChurnRiskScoringBatchTest {

    @isTest
    static void testBatchScoresActiveSubscriptionsWithElevatedRiskFactors() {
        Account acct = TestDataFactory.createAccount('Scoring Household', null, true);
        Service_Plan__c plan = new Service_Plan__c(Name = 'Scoring Plan', Plan_Type__c = 'Broadband', Monthly_Price__c = 60, Is_Active__c = true);
        insert plan;
        Subscription__c sub = new Subscription__c(
            Account__c = acct.Id,
            Service_Plan__c = plan.Id,
            Status__c = 'Active',
            Start_Date__c = Date.today().addMonths(-1),
            Monthly_Price__c = 75
        );
        insert sub;

        insert new Case(AccountId = acct.Id, Subject = 'Frequent outage complaint', Impacted_Service__c = sub.Id);

        Test.startTest();
        Database.executeBatch(new ChurnRiskScoringBatch());
        Test.stopTest();

        Churn_Risk_Score__c score = [SELECT Score__c, Risk_Factors__c FROM Churn_Risk_Score__c WHERE Subscription__c = :sub.Id];
        System.assert(score.Score__c > 0, 'a new subscription with an open case and above-catalog pricing should score above zero');
    }

    @isTest
    static void testBatchUpsertsRatherThanDuplicatingOnSecondRun() {
        Account acct = TestDataFactory.createAccount('Rerun Household', null, true);
        Service_Plan__c plan = new Service_Plan__c(Name = 'Rerun Plan', Plan_Type__c = 'TV', Monthly_Price__c = 40, Is_Active__c = true);
        insert plan;
        Subscription__c sub = new Subscription__c(
            Account__c = acct.Id,
            Service_Plan__c = plan.Id,
            Status__c = 'Active',
            Start_Date__c = Date.today().addYears(-2),
            Monthly_Price__c = 40
        );
        insert sub;

        Test.startTest();
        Database.executeBatch(new ChurnRiskScoringBatch());
        Database.executeBatch(new ChurnRiskScoringBatch());
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM Churn_Risk_Score__c WHERE Subscription__c = :sub.Id], 'a second run on the same day should update, not duplicate, the score row');
    }

    @isTest
    static void testSchedulerRegistersCronJob() {
        Test.startTest();
        System.schedule('Test Churn Scoring Schedule', '0 0 1 * * ?', new ChurnRiskScoringBatchScheduler());
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM CronTrigger WHERE CronJobDetail.Name = 'Test Churn Scoring Schedule']);
    }
}
