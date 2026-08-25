@isTest
private class SubscriptionServiceTest {

    @isTest
    static void testGetActivePlansExcludesInactivePlans() {
        insert new List<Service_Plan__c>{
            new Service_Plan__c(Name = 'Mobile Basic', Plan_Type__c = 'Mobile', Monthly_Price__c = 29.99, Is_Active__c = true),
            new Service_Plan__c(Name = 'Retired Broadband', Plan_Type__c = 'Broadband', Monthly_Price__c = 49.99, Is_Active__c = false)
        };

        Test.startTest();
        List<Service_Plan__c> activePlans = SubscriptionService.getActivePlans();
        Test.stopTest();

        System.assertEquals(1, activePlans.size(), 'inactive plans must not be returned');
        System.assertEquals('Mobile Basic', activePlans[0].Name);
    }

    @isTest
    static void testCreateSubscriptionInsertsSubscriptionAndAddOns() {
        Account acct = TestDataFactory.createAccount('Service Test Household', null, true);
        Service_Plan__c plan = new Service_Plan__c(Name = 'Bundle Standard', Plan_Type__c = 'Bundle', Monthly_Price__c = 99.99, Is_Active__c = true);
        insert plan;

        Test.startTest();
        Id subscriptionId = SubscriptionService.createSubscription(acct.Id, plan.Id, new List<String>{ 'Extra Data', 'Device Protection' });
        Test.stopTest();

        Subscription__c created = [SELECT Status__c, Monthly_Price__c, Account__c FROM Subscription__c WHERE Id = :subscriptionId];
        System.assertEquals('Pending Activation', created.Status__c);
        System.assertEquals(99.99, created.Monthly_Price__c);

        List<Subscription_Add_On__c> addOns = [SELECT Add_On_Name__c FROM Subscription_Add_On__c WHERE Subscription__c = :subscriptionId];
        System.assertEquals(2, addOns.size(), 'both requested add-ons should be created');
    }

    @isTest
    static void testCreateSubscriptionWithNoAddOnsSucceeds() {
        Account acct = TestDataFactory.createAccount('No Add Ons Household', null, true);
        Service_Plan__c plan = new Service_Plan__c(Name = 'Mobile Lite', Plan_Type__c = 'Mobile', Monthly_Price__c = 19.99, Is_Active__c = true);
        insert plan;

        Test.startTest();
        Id subscriptionId = SubscriptionService.createSubscription(acct.Id, plan.Id, new List<String>());
        Test.stopTest();

        System.assertEquals(0, [SELECT COUNT() FROM Subscription_Add_On__c WHERE Subscription__c = :subscriptionId]);
    }
}
