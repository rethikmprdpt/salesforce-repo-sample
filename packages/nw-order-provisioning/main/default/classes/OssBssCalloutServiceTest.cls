@isTest
private class OssBssCalloutServiceTest {

    @isTest
    static void testSendProvisioningRequestSuccessUpdatesStatusAndLogsIntegration() {
        Account acct = TestDataFactory.createAccount('Callout Success Household', null, true);
        Order ord = new Order(AccountId = acct.Id, EffectiveDate = Date.today(), Status = 'Draft');
        insert ord;
        Provisioning_Request__c request = new Provisioning_Request__c(Order__c = ord.Id, Status__c = 'Queued', Payload__c = '{"orderId":"' + ord.Id + '"}');
        insert request;

        Test.setMock(HttpCalloutMock.class, new OssBssCalloutMock());

        Test.startTest();
        OssBssCalloutService.sendProvisioningRequest(request.Id);
        Test.stopTest();

        Provisioning_Request__c updated = [SELECT Status__c, External_Request_Id__c FROM Provisioning_Request__c WHERE Id = :request.Id];
        System.assertEquals('Sent', updated.Status__c);
        System.assertEquals('OSS-TEST-0001', updated.External_Request_Id__c);

        List<Integration_Log__c> logs = [SELECT Status__c, System__c FROM Integration_Log__c WHERE Related_Record_Id__c = :ord.Id];
        System.assertEquals(1, logs.size(), 'exactly one Integration_Log__c should be written for this attempt');
        System.assertEquals('Success', logs[0].Status__c);
        System.assertEquals('OSS/BSS', logs[0].System__c);
    }

    @isTest
    static void testSendProvisioningRequestFailureMarksRequestFailed() {
        Account acct = TestDataFactory.createAccount('Callout Failure Household', null, true);
        Order ord = new Order(AccountId = acct.Id, EffectiveDate = Date.today(), Status = 'Draft');
        insert ord;
        Provisioning_Request__c request = new Provisioning_Request__c(Order__c = ord.Id, Status__c = 'Queued', Payload__c = '{}');
        insert request;

        Test.setMock(HttpCalloutMock.class, new OssBssCalloutMock(500, null));

        Test.startTest();
        OssBssCalloutService.sendProvisioningRequest(request.Id);
        Test.stopTest();

        Provisioning_Request__c updated = [SELECT Status__c FROM Provisioning_Request__c WHERE Id = :request.Id];
        System.assertEquals('Failed', updated.Status__c);

        List<Integration_Log__c> logs = [SELECT Status__c FROM Integration_Log__c WHERE Related_Record_Id__c = :ord.Id];
        System.assertEquals('Failure', logs[0].Status__c);
    }
}
