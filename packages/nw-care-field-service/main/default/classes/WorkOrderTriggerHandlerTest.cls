@isTest
private class WorkOrderTriggerHandlerTest {

    @isTest
    static void testCompletingWorkOrderClosesRelatedCase() {
        Account acct = TestDataFactory.createAccount('Work Order Household', null, true);
        Case c = new Case(AccountId = acct.Id, Subject = 'Needs technician visit', Truck_Roll_Required__c = true);
        insert c;

        WorkOrder wo = [SELECT Id, Status FROM WorkOrder WHERE Related_Case__c = :c.Id LIMIT 1];
        wo.Status = 'Completed';

        Test.startTest();
        update wo;
        Test.stopTest();

        Case updatedCase = [SELECT Status FROM Case WHERE Id = :c.Id];
        System.assertEquals('Closed', updatedCase.Status);
    }
}
