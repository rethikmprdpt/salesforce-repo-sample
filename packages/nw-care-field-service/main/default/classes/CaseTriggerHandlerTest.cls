@isTest
private class CaseTriggerHandlerTest {

    @isTest
    static void testCaseCorrelatesToOpenOutageByDescriptionMatch() {
        Account acct = TestDataFactory.createAccount('Outage Correlation Household', null, true);
        insert new Service_Outage__c(Name = 'Downtown Fiber Cut', Affected_Area__c = 'Riverside District', Status__c = 'Investigating', Start_Time__c = System.now());

        Case c = new Case(AccountId = acct.Id, Subject = 'No internet', Description = 'Customer in the Riverside District reports total outage.');

        Test.startTest();
        insert c;
        Test.stopTest();

        Case updated = [SELECT Related_Outage__c FROM Case WHERE Id = :c.Id];
        System.assertNotEquals(null, updated.Related_Outage__c, 'a case whose description matches an open outage area should be correlated');
    }

    @isTest
    static void testTruckRollRequiredCreatesWorkOrderOnce() {
        Account acct = TestDataFactory.createAccount('Truck Roll Household', null, true);
        Case c = new Case(AccountId = acct.Id, Subject = 'Router needs replacement', Truck_Roll_Required__c = false);
        insert c;

        c.Truck_Roll_Required__c = true;
        Test.startTest();
        update c;
        // A second, unrelated update should not create a duplicate WorkOrder.
        c.Subject = 'Router needs replacement (updated)';
        update c;
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM WorkOrder WHERE Related_Case__c = :c.Id]);
    }
}
