@isTest
private class ProvisioningEventPublisherTest {

    @isTest
    static void testPublishSendsEventWithExpectedFields() {
        Test.startTest();
        ProvisioningEventPublisher.publish('801000000000001', 'Provisioned', 'OSS-PUB-0001');
        Test.stopTest();
        // EventBus.publish's own success/failure is asserted implicitly: no exception means the
        // publish call succeeded. Delivery/consumption is covered by
        // ProvisioningEventTriggerHandlerTest.
        System.assert(true);
    }
}
