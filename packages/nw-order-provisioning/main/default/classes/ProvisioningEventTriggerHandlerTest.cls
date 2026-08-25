@isTest
private class ProvisioningEventTriggerHandlerTest {

    @isTest
    static void testEventUpdatesOrderStatusAndArchivesCallbackPayload() {
        Account acct = TestDataFactory.createAccount('Event Trigger Household', null, true);
        Order ord = new Order(AccountId = acct.Id, EffectiveDate = Date.today(), Status = 'Draft', Provisioning_Status__c = 'Submitted');
        insert ord;
        Provisioning_Request__c request = new Provisioning_Request__c(
            Order__c = ord.Id,
            Status__c = 'Sent',
            External_Request_Id__c = 'OSS-EVT-0001',
            Payload__c = '{}'
        );
        insert request;

        Provisioning_Event__e event = new Provisioning_Event__e(
            Order_Id__c = ord.Id,
            New_Status__c = 'Provisioned',
            Correlation_Id__c = 'OSS-EVT-0001'
        );

        Test.startTest();
        EventBus.publish(event);
        Test.stopTest();

        Order updatedOrder = [SELECT Provisioning_Status__c FROM Order WHERE Id = :ord.Id];
        System.assertEquals('Provisioned', updatedOrder.Provisioning_Status__c);

        List<OSS_Callback_Log__c> logs = [SELECT Id FROM OSS_Callback_Log__c WHERE Provisioning_Request__c = :request.Id];
        System.assertEquals(1, logs.size(), 'the event should be archived to OSS_Callback_Log__c');
    }
}
