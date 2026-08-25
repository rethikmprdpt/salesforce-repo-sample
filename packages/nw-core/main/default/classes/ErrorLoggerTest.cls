@isTest
private class ErrorLoggerTest {

    @isTest
    static void testLogFromExceptionInsertsErrorLog() {
        Test.startTest();
        try {
            Integer result = 1 / 0;
        } catch (Exception ex) {
            ErrorLogger.log(ex, 'ErrorLoggerTest', 'Test', 'unit-test-context');
        }
        Test.stopTest();

        List<Error_Log__c> logs = [SELECT Id, Message__c, Apex_Class__c, Context_Type__c, Severity__c FROM Error_Log__c];
        System.assertEquals(1, logs.size(), 'expected exactly one Error_Log__c row to be inserted');
        System.assertEquals('ErrorLoggerTest', logs[0].Apex_Class__c);
        System.assertEquals('Test', logs[0].Context_Type__c);
        System.assertEquals('Error', logs[0].Severity__c, 'exception overload should default severity to Error');
    }

    @isTest
    static void testLogTruncatesOversizedMessage() {
        String oversizedMessage = ''.leftPad(40000, 'X');

        Test.startTest();
        ErrorLogger.log(oversizedMessage, 'ErrorLoggerTest', 'Test', 'unit-test-context', 'Warning');
        Test.stopTest();

        Error_Log__c logRecord = [SELECT Message__c, Severity__c FROM Error_Log__c LIMIT 1];
        System.assertEquals(32768, logRecord.Message__c.length(), 'message should be truncated to the field length limit');
        System.assertEquals('Warning', logRecord.Severity__c);
    }

    @isTest
    static void testLogSwallowsInsertFailureWithoutThrowing() {
        // Blank Apex_Class__c would fail the required-field validation on Error_Log__c;
        // ErrorLogger must swallow that DML failure rather than let it escape the caller.
        Test.startTest();
        ErrorLogger.log('message with no owning class', null, 'Test', 'unit-test-context', 'Warning');
        Test.stopTest();

        System.assertEquals(0, [SELECT COUNT() FROM Error_Log__c], 'a failed logging insert must not throw, and must not leave a partial row');
    }
}
