@isTest
private class SubscriptionTriggerHandlerTest {

    private static Subscription__c buildSubscription(Id accountId, Id servicePlanId, String status, Date startDate) {
        return new Subscription__c(
            Account__c = accountId,
            Service_Plan__c = servicePlanId,
            Status__c = status,
            Start_Date__c = startDate,
            Monthly_Price__c = 49.99
        );
    }

    @isTest
    static void testActivationWithoutStartDateIsBlocked() {
        Account acct = TestDataFactory.createAccount('Guard Rail Household', null, true);
        Service_Plan__c plan = new Service_Plan__c(Name = 'Mobile Basic', Plan_Type__c = 'Mobile', Monthly_Price__c = 39.99);
        insert plan;

        Subscription__c sub = buildSubscription(acct.Id, plan.Id, 'Pending Activation', null);
        insert sub;

        sub.Status__c = 'Active';
        Boolean threw = false;
        try {
            Test.startTest();
            update sub;
            Test.stopTest();
        } catch (DmlException dmlEx) {
            threw = true;
            System.assert(dmlEx.getMessage().contains('Start Date is required'), 'expected the custom validation message');
        }

        System.assertEquals(true, threw, 'activating a Subscription without a Start Date must be blocked');
    }

    @isTest
    static void testCancellationDefaultsEndDate() {
        Account acct = TestDataFactory.createAccount('End Date Household', null, true);
        Service_Plan__c plan = new Service_Plan__c(Name = 'Broadband 500', Plan_Type__c = 'Broadband', Monthly_Price__c = 79.99);
        insert plan;

        Subscription__c sub = buildSubscription(acct.Id, plan.Id, 'Active', Date.today().addMonths(-6));
        insert sub;

        sub.Status__c = 'Cancelled';
        Test.startTest();
        update sub;
        Test.stopTest();

        Subscription__c updated = [SELECT End_Date__c FROM Subscription__c WHERE Id = :sub.Id];
        System.assertEquals(Date.today(), updated.End_Date__c, 'cancelling should default End Date to today when not already set');
    }
}
