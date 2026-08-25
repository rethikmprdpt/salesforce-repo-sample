@isTest
private class OrderTriggerHandlerTest {

    @isTest
    static void testProvisioningStatusSubmittedEnqueuesProvisioningRequest() {
        Account acct = TestDataFactory.createAccount('Order Trigger Household', null, true);
        Order ord = new Order(AccountId = acct.Id, EffectiveDate = Date.today(), Status = 'Draft', Provisioning_Status__c = 'Not Started');
        insert ord;

        Test.setMock(HttpCalloutMock.class, new OssBssCalloutMock());

        ord.Provisioning_Status__c = 'Submitted';
        Test.startTest();
        update ord;
        Test.stopTest();

        List<Provisioning_Request__c> requests = [SELECT Id FROM Provisioning_Request__c WHERE Order__c = :ord.Id];
        System.assertEquals(1, requests.size(), 'moving Provisioning_Status__c to Submitted should enqueue exactly one provisioning request');
    }

    @isTest
    static void testUnrelatedStatusChangeDoesNotEnqueueProvisioning() {
        Account acct = TestDataFactory.createAccount('No Provisioning Household', null, true);
        Order ord = new Order(AccountId = acct.Id, EffectiveDate = Date.today(), Status = 'Draft', Provisioning_Status__c = 'Not Started');
        insert ord;

        ord.Status = 'Activated';
        Test.startTest();
        update ord;
        Test.stopTest();

        System.assertEquals(0, [SELECT COUNT() FROM Provisioning_Request__c WHERE Order__c = :ord.Id]);
    }
}
