@isTest
private class ProvisioningSubmitQueueableTest {

    @isTest
    static void testExecuteSubmitsProvisioningRequest() {
        Account acct = TestDataFactory.createAccount('Queueable Test Household', null, true);
        Order ord = new Order(AccountId = acct.Id, EffectiveDate = Date.today(), Status = 'Draft');
        insert ord;

        Test.setMock(HttpCalloutMock.class, new OssBssCalloutMock());

        Test.startTest();
        System.enqueueJob(new ProvisioningSubmitQueueable(ord.Id));
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM Provisioning_Request__c WHERE Order__c = :ord.Id]);
    }
}
