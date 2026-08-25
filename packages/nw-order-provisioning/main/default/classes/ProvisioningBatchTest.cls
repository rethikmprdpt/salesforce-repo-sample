@isTest
private class ProvisioningBatchTest {

    @isTest
    static void testExecuteRetriesStuckRequestAndIncrementsRetryCount() {
        Account acct = TestDataFactory.createAccount('Batch Retry Household', null, true);
        Order ord = new Order(AccountId = acct.Id, EffectiveDate = Date.today(), Status = 'Draft');
        insert ord;
        Provisioning_Request__c stuckRequest = new Provisioning_Request__c(
            Order__c = ord.Id,
            Status__c = 'Failed',
            Payload__c = '{}',
            Retry_Count__c = 1
        );
        insert stuckRequest;

        Test.setMock(HttpCalloutMock.class, new OssBssCalloutMock());

        // LastModifiedDate can't be backdated from a test, so start()'s "stuck for 30+ minutes"
        // filter can't be exercised end-to-end here; call execute() directly to unit-test the
        // retry/increment behavior instead.
        Test.startTest();
        new ProvisioningBatch().execute(null, new List<Provisioning_Request__c>{ stuckRequest });
        Test.stopTest();

        Provisioning_Request__c updated = [SELECT Retry_Count__c, Status__c FROM Provisioning_Request__c WHERE Id = :stuckRequest.Id];
        System.assertEquals(2, updated.Retry_Count__c, 'retry count should increment by exactly one');
    }

    @isTest
    static void testStartReturnsQueryLocatorWithoutError() {
        Test.startTest();
        Database.executeBatch(new ProvisioningBatch());
        Test.stopTest();
        // Nothing stuck exists in this org yet — this just proves start()'s query is valid SOQL.
        System.assertEquals(0, [SELECT COUNT() FROM AsyncApexJob WHERE Status = 'Failed' AND ApexClass.Name = 'ProvisioningBatch']);
    }

    @isTest
    static void testSchedulerRegistersCronJob() {
        Test.startTest();
        System.schedule('Test Provisioning Batch Schedule', '0 0 3 * * ?', new ProvisioningBatchScheduler());
        Test.stopTest();

        System.assertEquals(1, [SELECT COUNT() FROM CronTrigger WHERE CronJobDetail.Name = 'Test Provisioning Batch Schedule']);
    }
}
