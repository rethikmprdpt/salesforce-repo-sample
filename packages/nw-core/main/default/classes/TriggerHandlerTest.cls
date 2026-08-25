@isTest
private class TriggerHandlerTest {

    private class TestHandler extends TriggerHandler {
        public Integer beforeInsertCalls = 0;
        public Integer afterUpdateCalls = 0;

        protected override SObjectType getSObjectType() {
            return Account.SObjectType;
        }

        protected override void beforeInsert() {
            beforeInsertCalls++;
        }

        protected override void afterUpdate(Map<Id, SObject> oldMap) {
            afterUpdateCalls++;
        }

        public Boolean callHasAlreadyProcessed(Id recordId) {
            return hasAlreadyProcessed(recordId);
        }

        public void simulateContext(System.TriggerOperation op, List<SObject> records) {
            forceTriggerContext(true, records, null, null, null, op);
        }
    }

    @isTest
    static void testDispatchesBeforeInsertWhenInTriggerContext() {
        TestHandler handler = new TestHandler();
        handler.simulateContext(System.TriggerOperation.BEFORE_INSERT, new List<Account>{ new Account(Name = 'Acme Wireless') });

        Test.startTest();
        handler.run();
        Test.stopTest();

        System.assertEquals(1, handler.beforeInsertCalls, 'beforeInsert should fire exactly once for a BEFORE_INSERT context');
    }

    @isTest
    static void testRunNoOpsOutsideOfTriggerContext() {
        TestHandler handler = new TestHandler();

        Test.startTest();
        handler.run();
        Test.stopTest();

        System.assertEquals(0, handler.beforeInsertCalls, 'run() must no-op when the handler was not constructed inside a real trigger');
    }

    @isTest
    static void testBypassedSObjectTypeSkipsDispatch() {
        TestHandler handler = new TestHandler();
        handler.simulateContext(System.TriggerOperation.BEFORE_INSERT, new List<Account>{ new Account(Name = 'Acme Wireless') });
        TestDataFactory.bypassTrigger(Account.SObjectType);

        try {
            Test.startTest();
            handler.run();
            Test.stopTest();

            System.assertEquals(0, handler.beforeInsertCalls, 'a bypassed SObjectType must not dispatch to beforeInsert');
        } finally {
            TestDataFactory.clearBypass(Account.SObjectType);
        }
    }

    @isTest
    static void testHasAlreadyProcessedRecursionGuard() {
        TestHandler handler = new TestHandler();
        Account acct = TestDataFactory.createAccount('Recursion Guard Test', null, true);

        System.assertEquals(false, handler.callHasAlreadyProcessed(acct.Id), 'first call for a record id should not be flagged as processed');
        System.assertEquals(true, handler.callHasAlreadyProcessed(acct.Id), 'second call for the same record id should be flagged as already processed');
    }
}
