/**
 * @AuraEnabled surface for the churnRiskDashboard and retentionOfferApprovalPanel LWCs.
 */
public with sharing class RetentionOfferService {

    private static final Decimal AUTO_APPROVE_THRESHOLD = 10;

    @AuraEnabled
    public static Id createOffer(Id subscriptionId, Decimal discountPercent, String justification) {
        try {
            Retention_Offer__c offer = new Retention_Offer__c(
                Subscription__c = subscriptionId,
                Discount_Percent__c = discountPercent,
                Justification__c = justification,
                Status__c = 'Draft',
                Expiration_Date__c = Date.today().addDays(30)
            );
            insert offer;

            if (discountPercent <= AUTO_APPROVE_THRESHOLD) {
                // Below the manager-approval threshold: approve immediately rather than
                // routing through Retention_Offer_Approval at all.
                offer.Status__c = 'Approved';
                update offer;
            } else {
                Approval.ProcessSubmitRequest submitRequest = new Approval.ProcessSubmitRequest();
                submitRequest.setObjectId(offer.Id);
                submitRequest.setSubmitterId(UserInfo.getUserId());
                submitRequest.setProcessDefinitionNameOrId('Retention_Offer_Approval');
                Approval.process(submitRequest);
            }

            return offer.Id;
        } catch (Exception ex) {
            ErrorLogger.log(ex, 'RetentionOfferService', 'LWC', 'createOffer');
            throw new AuraHandledException(ex.getMessage());
        }
    }

    @AuraEnabled(cacheable=true)
    public static Retention_Offer__c getOfferApprovalStatus(Id offerId) {
        return [SELECT Id, Status__c, Discount_Percent__c, Subscription__c, Expiration_Date__c FROM Retention_Offer__c WHERE Id = :offerId LIMIT 1];
    }

    @AuraEnabled(cacheable=true)
    public static List<Churn_Risk_Score__c> getAtRiskSubscriptions(Integer minScore) {
        return [
            SELECT Id, Score__c, Risk_Factors__c, Subscription__c, Subscription__r.Account__r.Name, Subscription__r.Service_Plan__r.Name
            FROM Churn_Risk_Score__c
            WHERE Score__c >= :minScore
            ORDER BY Score__c DESC
            LIMIT 50
        ];
    }
}
