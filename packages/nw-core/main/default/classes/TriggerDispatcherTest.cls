@isTest
private class TriggerDispatcherTest {

    private class SpyHandler extends TriggerHandler {
        public Boolean runWasCalled = false;

        protected override SObjectType getSObjectType() {
            return Account.SObjectType;
        }

        public override void run() {
            runWasCalled = true;
        }
    }

    @isTest
    static void testDispatcherDelegatesToHandlerRun() {
        SpyHandler handler = new SpyHandler();

        Test.startTest();
        TriggerDispatcher.run(handler);
        Test.stopTest();

        System.assertEquals(true, handler.runWasCalled, 'TriggerDispatcher.run must delegate to handler.run()');
    }
}
