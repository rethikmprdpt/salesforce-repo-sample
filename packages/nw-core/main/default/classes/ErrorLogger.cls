/**
 * Repo-wide exception/error capture into Error_Log__c. Never throws from within the logger
 * itself -- if the insert fails (e.g. mixed DML in a trigger context), it falls back to
 * System.debug so a logging failure never masks or replaces the original error.
 */
public without sharing class ErrorLogger {

    private static final Integer MAX_FIELD_LENGTH = 32768;
    private static final String DEFAULT_SEVERITY = 'Error';

    public static void log(Exception ex, String apexClassName, String contextType, String contextId) {
        insertLog(ex.getMessage(), ex.getStackTraceString(), apexClassName, contextType, contextId, DEFAULT_SEVERITY);
    }

    public static void log(String message, String apexClassName, String contextType, String contextId, String severity) {
        insertLog(message, null, apexClassName, contextType, contextId, severity);
    }

    private static void insertLog(
        String message,
        String stackTrace,
        String apexClassName,
        String contextType,
        String contextId,
        String severity
    ) {
        Error_Log__c logRecord = new Error_Log__c(
            Message__c = truncate(message),
            Stack_Trace__c = truncate(stackTrace),
            Apex_Class__c = apexClassName,
            Context_Type__c = contextType,
            Context_Id__c = contextId,
            Severity__c = String.isBlank(severity) ? DEFAULT_SEVERITY : severity
        );

        try {
            insert logRecord;
        } catch (Exception loggingException) {
            System.debug(
                LoggingLevel.ERROR,
                'ErrorLogger failed to insert Error_Log__c (' + loggingException.getMessage() + '). Original message: ' + message
            );
        }
    }

    private static String truncate(String value) {
        if (String.isBlank(value)) {
            return value;
        }
        return value.length() > MAX_FIELD_LENGTH ? value.substring(0, MAX_FIELD_LENGTH) : value;
    }
}
