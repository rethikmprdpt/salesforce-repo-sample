/**
 * DEMO/TEST ONLY. Simulates the external OSS/BSS system's async callback so the full
 * submit -> external acknowledgement -> status update loop can be exercised end-to-end inside
 * a single org, without a real external system. This package is deployed only as far as
 * nw-sit and is NEVER promoted to nw-uat or nw-production — see
 * copado/environments/environments.md. In a real environment this same shape of update
 * arrives via the actual Provisioning_Event__e path (see ProvisioningEventTriggerHandler in
 * nw-order-provisioning), not this REST endpoint.
 */
@RestResource(urlMapping='/ossbss/callback/*')
global without sharing class MockOssBssCallbackResource {

    @HttpPost
    global static void handleCallback() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;

        try {
            Map<String, Object> body = (Map<String, Object>) JSON.deserializeUntyped(req.requestBody.toString());
            String correlationId = (String) body.get('correlationId');
            String newStatus = (String) body.get('status');

            List<Provisioning_Request__c> requests = [
                SELECT Id, Order__c
                FROM Provisioning_Request__c
                WHERE External_Request_Id__c = :correlationId
                LIMIT 1
            ];

            if (requests.isEmpty()) {
                res.statusCode = 404;
                res.responseBody = Blob.valueOf('{"result":"no matching provisioning request"}');
                return;
            }

            Provisioning_Request__c request = requests[0];

            insert new OSS_Callback_Log__c(
                Provisioning_Request__c = request.Id,
                Raw_Payload__c = req.requestBody.toString(),
                Received_Date__c = System.now()
            );

            if (request.Order__c != null) {
                update new Order(Id = request.Order__c, Provisioning_Status__c = newStatus);
            }

            res.statusCode = 200;
            res.responseBody = Blob.valueOf('{"result":"ok"}');
        } catch (Exception ex) {
            ErrorLogger.log(ex, 'MockOssBssCallbackResource', 'REST', req.requestURI);
            res.statusCode = 500;
            res.responseBody = Blob.valueOf('{"result":"error"}');
        }
    }
}
