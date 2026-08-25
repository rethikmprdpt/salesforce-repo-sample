/**
 * Shared SOQL for Subscription__c, reused by this package's LWC controllers and by
 * downstream packages (nw-retention-loyalty's churn scoring reads via
 * getSubscriptionsWithRiskFactors).
 */
public with sharing class SubscriptionSelector {

    public static List<Subscription__c> getActiveSubscriptionsByAccountId(Id accountId) {
        return [
            SELECT Id, Name, Account__c, Service_Plan__c, Service_Plan__r.Name, Status__c, Start_Date__c, End_Date__c,
                Monthly_Price__c, External_Subscription_Id__c
            FROM Subscription__c
            WHERE Account__c = :accountId AND Status__c = 'Active'
            ORDER BY Start_Date__c DESC
        ];
    }

    public static List<Subscription__c> getAllByAccountId(Id accountId) {
        return [
            SELECT Id, Name, Account__c, Service_Plan__c, Service_Plan__r.Name, Status__c, Start_Date__c, End_Date__c,
                Monthly_Price__c, External_Subscription_Id__c
            FROM Subscription__c
            WHERE Account__c = :accountId
            ORDER BY Start_Date__c DESC
        ];
    }

    /**
     * Used by nw-retention-loyalty's ChurnRiskScoringBatch: pulls the fields its scoring
     * heuristic needs (tenure, price, related case volume is queried separately by that
     * package since Case isn't visible from this package).
     */
    public static List<Subscription__c> getSubscriptionsWithRiskFactors(Set<Id> subscriptionIds) {
        return [
            SELECT Id, Account__c, Service_Plan__c, Service_Plan__r.Monthly_Price__c, Status__c, Start_Date__c, Monthly_Price__c
            FROM Subscription__c
            WHERE Id IN :subscriptionIds AND Status__c = 'Active'
        ];
    }

    public static List<Subscription__c> getActiveSubscriptionIds() {
        return [SELECT Id, Account__c, Start_Date__c, Monthly_Price__c, Service_Plan__r.Monthly_Price__c FROM Subscription__c WHERE Status__c = 'Active'];
    }

    /** Backs the subscriptionTimeline LWC's read-only history view. */
    @AuraEnabled(cacheable=true)
    public static List<Subscription__c> getSubscriptionTimeline(Id accountId) {
        return getAllByAccountId(accountId);
    }
}
