/**
 * @AuraEnabled surface consumed by the planBuilder LWC.
 */
public with sharing class SubscriptionService {

    @AuraEnabled(cacheable=true)
    public static List<Service_Plan__c> getActivePlans() {
        try {
            return [
                SELECT Id, Name, Plan_Type__c, Monthly_Price__c, Data_Allowance_GB__c
                FROM Service_Plan__c
                WHERE Is_Active__c = true
                ORDER BY Plan_Type__c, Monthly_Price__c
            ];
        } catch (Exception ex) {
            ErrorLogger.log(ex, 'SubscriptionService', 'LWC', 'getActivePlans');
            throw new AuraHandledException(ex.getMessage());
        }
    }

    @AuraEnabled
    public static Id createSubscription(Id accountId, Id servicePlanId, List<String> addOnNames) {
        try {
            Service_Plan__c plan = [SELECT Id, Monthly_Price__c FROM Service_Plan__c WHERE Id = :servicePlanId LIMIT 1];

            Subscription__c subscription = new Subscription__c(
                Account__c = accountId,
                Service_Plan__c = servicePlanId,
                Status__c = 'Pending Activation',
                Monthly_Price__c = plan.Monthly_Price__c
            );
            insert subscription;

            if (addOnNames != null && !addOnNames.isEmpty()) {
                List<Subscription_Add_On__c> addOns = new List<Subscription_Add_On__c>();
                for (String addOnName : addOnNames) {
                    addOns.add(new Subscription_Add_On__c(Subscription__c = subscription.Id, Add_On_Name__c = addOnName));
                }
                insert addOns;
            }

            return subscription.Id;
        } catch (Exception ex) {
            ErrorLogger.log(ex, 'SubscriptionService', 'LWC', 'createSubscription');
            throw new AuraHandledException(ex.getMessage());
        }
    }
}
