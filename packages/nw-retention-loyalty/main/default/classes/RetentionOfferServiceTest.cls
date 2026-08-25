@isTest
private class RetentionOfferServiceTest {

    private static Subscription__c createSubscription(Account acct) {
        Service_Plan__c plan = new Service_Plan__c(Name = 'Retention Test Plan', Plan_Type__c = 'Mobile', Monthly_Price__c = 49.99, Is_Active__c = true);
        insert plan;
        Subscription__c sub = new Subscription__c(
            Account__c = acct.Id,
            Service_Plan__c = plan.Id,
            Status__c = 'Active',
            Start_Date__c = Date.today().addYears(-1),
            Monthly_Price__c = 49.99
        );
        insert sub;
        return sub;
    }

    @isTest
    static void testCreateOfferAtOrBelowThresholdAutoApproves() {
        Account acct = TestDataFactory.createAccount('Auto Approve Household', null, true);
        Subscription__c sub = createSubscription(acct);

        Test.startTest();
        Id offerId = RetentionOfferService.createOffer(sub.Id, 10, 'Loyal customer, small nudge to stay.');
        Test.stopTest();

        Retention_Offer__c offer = [SELECT Status__c FROM Retention_Offer__c WHERE Id = :offerId];
        System.assertEquals('Approved', offer.Status__c, 'offers at or below the auto-approve threshold should be approved immediately');
    }

    @isTest
    static void testCreateOfferAboveThresholdSubmitsForApproval() {
        Account acct = TestDataFactory.createAccount('Manager Approval Household', null, true);
        Subscription__c sub = createSubscription(acct);

        Test.startTest();
        Id offerId = RetentionOfferService.createOffer(sub.Id, 25, 'High-value account flagged as high risk; escalate for a larger discount.');
        Test.stopTest();

        Retention_Offer__c offer = [SELECT Status__c FROM Retention_Offer__c WHERE Id = :offerId];
        System.assertEquals('Pending Approval', offer.Status__c, 'offers above the auto-approve threshold should be routed for approval');
    }

    @isTest
    static void testGetAtRiskSubscriptionsFiltersByMinimumScore() {
        Account acct = TestDataFactory.createAccount('At Risk Household', null, true);
        Subscription__c sub = createSubscription(acct);
        insert new Churn_Risk_Score__c(Subscription__c = sub.Id, Score__c = 75, Risk_Factors__c = 'test', Calculated_Date__c = Date.today());

        Account lowRiskAcct = TestDataFactory.createAccount('Low Risk Household', null, true);
        Subscription__c lowRiskSub = createSubscription(lowRiskAcct);
        insert new Churn_Risk_Score__c(Subscription__c = lowRiskSub.Id, Score__c = 20, Risk_Factors__c = 'test', Calculated_Date__c = Date.today());

        List<Churn_Risk_Score__c> results = RetentionOfferService.getAtRiskSubscriptions(50);
        System.assertEquals(1, results.size(), 'only the subscription scoring at or above the threshold should be returned');
        System.assertEquals(sub.Id, results[0].Subscription__c);
    }

    @isTest
    static void testGetOfferApprovalStatusReturnsCurrentStatus() {
        Account acct = TestDataFactory.createAccount('Status Check Household', null, true);
        Subscription__c sub = createSubscription(acct);
        Id offerId = RetentionOfferService.createOffer(sub.Id, 5, 'Small courtesy discount.');

        Retention_Offer__c status = RetentionOfferService.getOfferApprovalStatus(offerId);
        System.assertEquals('Approved', status.Status__c);
    }
}
