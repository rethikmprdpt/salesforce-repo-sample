@isTest
private class MockOssBssCallbackResourceTest {

    @isTest
    static void testCallbackUpdatesOrderAndArchivesRawPayload() {
        Account acct = TestDataFactory.createAccount('Mock Callback Household', null, true);
        Order ord = new Order(AccountId = acct.Id, EffectiveDate = Date.today(), Status = 'Draft', Provisioning_Status__c = 'Submitted');
        insert ord;
        Provisioning_Request__c request = new Provisioning_Request__c(
            Order__c = ord.Id,
            Status__c = 'Sent',
            External_Request_Id__c = 'OSS-MOCK-0001',
            Payload__c = '{}'
        );
        insert request;

        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/ossbss/callback/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('{"correlationId":"OSS-MOCK-0001","status":"Provisioned"}');
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        MockOssBssCallbackResource.handleCallback();
        Test.stopTest();

        Order updated = [SELECT Provisioning_Status__c FROM Order WHERE Id = :ord.Id];
        System.assertEquals('Provisioned', updated.Provisioning_Status__c);
        System.assertEquals(200, RestContext.response.statusCode);

        List<OSS_Callback_Log__c> logs = [SELECT Id FROM OSS_Callback_Log__c WHERE Provisioning_Request__c = :request.Id];
        System.assertEquals(1, logs.size());
    }

    @isTest
    static void testCallbackWithUnknownCorrelationIdReturns404() {
        RestRequest req = new RestRequest();
        req.requestURI = '/services/apexrest/ossbss/callback/';
        req.httpMethod = 'POST';
        req.requestBody = Blob.valueOf('{"correlationId":"OSS-UNKNOWN-0001","status":"Provisioned"}');
        RestContext.request = req;
        RestContext.response = new RestResponse();

        Test.startTest();
        MockOssBssCallbackResource.handleCallback();
        Test.stopTest();

        System.assertEquals(404, RestContext.response.statusCode);
    }
}
