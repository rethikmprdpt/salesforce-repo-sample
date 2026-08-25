@isTest
private class CaseCockpitControllerTest {

    @isTest
    static void testGetCaseContextReturnsCaseSubscriptionsAndMilestones() {
        Account acct = TestDataFactory.createAccount('Cockpit Test Household', null, true);
        Service_Plan__c plan = new Service_Plan__c(Name = 'Broadband Pro', Plan_Type__c = 'Broadband', Monthly_Price__c = 89.99, Is_Active__c = true);
        insert plan;
        Subscription__c sub = new Subscription__c(Account__c = acct.Id, Service_Plan__c = plan.Id, Status__c = 'Active', Start_Date__c = Date.today(), Monthly_Price__c = 89.99);
        insert sub;

        Case c = new Case(AccountId = acct.Id, Subject = 'Slow speeds', Impacted_Service__c = sub.Id);
        insert c;

        Test.startTest();
        CaseCockpitController.CaseContext context = CaseCockpitController.getCaseContext(c.Id);
        Test.stopTest();

        System.assertEquals(c.Id, context.caseRecord.Id);
        System.assertEquals(1, context.subscriptions.size(), 'the account active subscription should be included');
        System.assertNotEquals(null, context.milestones, 'milestones list should be populated (possibly empty) rather than null');
    }
}
