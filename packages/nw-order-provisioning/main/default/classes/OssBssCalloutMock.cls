@isTest
public class OssBssCalloutMock implements HttpCalloutMock {

    private final Integer statusCode;
    private final String externalRequestId;

    public OssBssCalloutMock() {
        this(200, 'OSS-TEST-0001');
    }

    public OssBssCalloutMock(Integer statusCode, String externalRequestId) {
        this.statusCode = statusCode;
        this.externalRequestId = externalRequestId;
    }

    public HttpResponse respond(HttpRequest request) {
        HttpResponse response = new HttpResponse();
        response.setStatusCode(statusCode);
        response.setHeader('Content-Type', 'application/json');

        if (statusCode >= 200 && statusCode < 300) {
            response.setBody(JSON.serialize(new Map<String, Object>{ 'externalRequestId' => externalRequestId, 'status' => 'Acknowledged' }));
        } else {
            response.setBody(JSON.serialize(new Map<String, Object>{ 'error' => 'simulated OSS/BSS failure' }));
        }
        return response;
    }
}
