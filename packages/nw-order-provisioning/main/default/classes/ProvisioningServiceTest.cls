@isTest
private class ProvisioningServiceTest {

    @isTest
    static void testSubmitProvisioningRequestCreatesRequestAndSendsCallout() {
        Account acct = TestDataFactory.createAccount('Provisioning Service Household', null, true);
        Order ord = new Order(
            AccountId = acct.Id,
            EffectiveDate = Date.today(),
            Status = 'Draft',
            Requested_Install_Date__c = Date.today().addDays(7)
        );
        insert ord;

        Test.setMock(HttpCalloutMock.class, new OssBssCalloutMock());

        Test.startTest();
        Id requestId = ProvisioningService.submitProvisioningRequest(ord.Id);
        Test.stopTest();

        Provisioning_Request__c request = [SELECT Status__c, Order__c, Payload__c FROM Provisioning_Request__c WHERE Id = :requestId];
        System.assertEquals(ord.Id, request.Order__c);
        System.assertEquals('Sent', request.Status__c, 'ProvisioningService should hand the new request straight to the callout service');
        System.assert(request.Payload__c.contains(String.valueOf(ord.Id)), 'payload should include the order id');
    }
}
