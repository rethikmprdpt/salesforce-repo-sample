/**
 * Outbound HTTP integration to the external OSS/BSS system via the OSS_BSS_API Named
 * Credential. Every attempt is archived to nw-core's Integration_Log__c regardless of
 * outcome; failures also update the Provisioning_Request__c so ProvisioningBatch can retry.
 */
public without sharing class OssBssCalloutService {

    private static final String NAMED_CREDENTIAL = 'callout:OSS_BSS_API';
    private static final String PROVISIONING_ENDPOINT = '/v1/provisioning-requests';

    public static void sendProvisioningRequest(Id provisioningRequestId) {
        Provisioning_Request__c request = [
            SELECT Id, Payload__c, Order__c, Retry_Count__c
            FROM Provisioning_Request__c
            WHERE Id = :provisioningRequestId
            LIMIT 1
        ];

        HttpRequest httpRequest = new HttpRequest();
        httpRequest.setEndpoint(NAMED_CREDENTIAL + PROVISIONING_ENDPOINT);
        httpRequest.setMethod('POST');
        httpRequest.setHeader('Content-Type', 'application/json');
        httpRequest.setBody(request.Payload__c);
        httpRequest.setTimeout(30000);

        Integer statusCode;
        String responseBody;
        Boolean success = false;

        try {
            HttpResponse response = new Http().send(httpRequest);
            statusCode = response.getStatusCode();
            responseBody = response.getBody();
            success = statusCode >= 200 && statusCode < 300;

            if (success) {
                Map<String, Object> parsed = (Map<String, Object>) JSON.deserializeUntyped(responseBody);
                request.Status__c = 'Sent';
                request.External_Request_Id__c = (String) parsed.get('externalRequestId');
            } else {
                request.Status__c = 'Failed';
            }
            update request;
        } catch (Exception ex) {
            request.Status__c = 'Failed';
            update request;
            ErrorLogger.log(ex, 'OssBssCalloutService', 'REST', String.valueOf(provisioningRequestId));
        }

        logIntegrationAttempt(request, statusCode, responseBody, success);
    }

    private static void logIntegrationAttempt(Provisioning_Request__c request, Integer statusCode, String responseBody, Boolean success) {
        Integration_Log__c log = new Integration_Log__c(
            Direction__c = 'Outbound',
            System__c = 'OSS/BSS',
            Endpoint__c = PROVISIONING_ENDPOINT,
            Request_Payload__c = request.Payload__c,
            Response_Payload__c = responseBody,
            Status__c = success ? 'Success' : 'Failure',
            Correlation_Id__c = request.External_Request_Id__c,
            Related_Record_Id__c = request.Order__c,
            Http_Status_Code__c = statusCode
        );
        try {
            insert log;
        } catch (Exception loggingEx) {
            System.debug(LoggingLevel.ERROR, 'OssBssCalloutService failed to write Integration_Log__c: ' + loggingEx.getMessage());
        }
    }
}
