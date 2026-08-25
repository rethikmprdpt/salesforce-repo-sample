@isTest
private class SubscriptionSelectorTest {

    @isTest
    static void testGetActiveSubscriptionsByAccountIdReturnsOnlyActive() {
        Account acct = TestDataFactory.createAccount('Selector Test Household', null, true);
        Service_Plan__c plan = new Service_Plan__c(Name = 'TV Standard', Plan_Type__c = 'TV', Monthly_Price__c = 59.99);
        insert plan;

        insert new List<Subscription__c>{
            new Subscription__c(Account__c = acct.Id, Service_Plan__c = plan.Id, Status__c = 'Active', Start_Date__c = Date.today(), Monthly_Price__c = 59.99),
            new Subscription__c(Account__c = acct.Id, Service_Plan__c = plan.Id, Status__c = 'Cancelled', Start_Date__c = Date.today().addYears(-1), End_Date__c = Date.today(), Monthly_Price__c = 59.99)
        };

        List<Subscription__c> active = SubscriptionSelector.getActiveSubscriptionsByAccountId(acct.Id);
        System.assertEquals(1, active.size(), 'only the Active subscription should be returned');
        System.assertEquals('Active', active[0].Status__c);
    }

    @isTest
    static void testGetSubscriptionsWithRiskFactorsFiltersToRequestedIdsAndActiveOnly() {
        Account acct = TestDataFactory.createAccount('Risk Factor Household', null, true);
        Service_Plan__c plan = new Service_Plan__c(Name = 'Bundle Premium', Plan_Type__c = 'Bundle', Monthly_Price__c = 129.99);
        insert plan;

        Subscription__c activeSub = new Subscription__c(Account__c = acct.Id, Service_Plan__c = plan.Id, Status__c = 'Active', Start_Date__c = Date.today(), Monthly_Price__c = 129.99);
        Subscription__c cancelledSub = new Subscription__c(Account__c = acct.Id, Service_Plan__c = plan.Id, Status__c = 'Cancelled', Start_Date__c = Date.today().addYears(-1), End_Date__c = Date.today(), Monthly_Price__c = 129.99);
        insert new List<Subscription__c>{ activeSub, cancelledSub };

        List<Subscription__c> results = SubscriptionSelector.getSubscriptionsWithRiskFactors(
            new Set<Id>{ activeSub.Id, cancelledSub.Id }
        );

        System.assertEquals(1, results.size(), 'cancelled subscriptions must be excluded even when their id is requested');
        System.assertEquals(activeSub.Id, results[0].Id);
    }

    @isTest
    static void testGetSubscriptionTimelineReturnsAllStatuses() {
        Account acct = TestDataFactory.createAccount('Timeline Household', null, true);
        Service_Plan__c plan = new Service_Plan__c(Name = 'Mobile Family', Plan_Type__c = 'Mobile', Monthly_Price__c = 89.99);
        insert plan;

        insert new List<Subscription__c>{
            new Subscription__c(Account__c = acct.Id, Service_Plan__c = plan.Id, Status__c = 'Active', Start_Date__c = Date.today(), Monthly_Price__c = 89.99),
            new Subscription__c(Account__c = acct.Id, Service_Plan__c = plan.Id, Status__c = 'Cancelled', Start_Date__c = Date.today().addYears(-2), End_Date__c = Date.today().addYears(-1), Monthly_Price__c = 79.99)
        };

        List<Subscription__c> timeline = SubscriptionSelector.getSubscriptionTimeline(acct.Id);
        System.assertEquals(2, timeline.size(), 'timeline should include both active and past subscriptions');
    }
}
