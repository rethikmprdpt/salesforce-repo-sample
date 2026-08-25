/**
 * Backs the careAgentCockpit LWC: one call that returns the Case plus everything an agent
 * needs at a glance (related subscriptions, SLA milestone status, any correlated outage).
 */
public with sharing class CaseCockpitController {

    @AuraEnabled(cacheable=true)
    public static CaseContext getCaseContext(Id caseId) {
        Case c = [
            SELECT Id, CaseNumber, Subject, Status, Priority, AccountId, Impacted_Service__c,
                Impacted_Service__r.Name, Related_Outage__c, Related_Outage__r.Status__c, EntitlementId
            FROM Case
            WHERE Id = :caseId
            LIMIT 1
        ];

        List<Subscription__c> subscriptions = c.AccountId != null
            ? SubscriptionSelector.getActiveSubscriptionsByAccountId(c.AccountId)
            : new List<Subscription__c>();

        List<CaseMilestone> milestones = [
            SELECT Id, MilestoneTypeId, MilestoneType.Name, TargetDate, CompletionDate, IsCompleted
            FROM CaseMilestone
            WHERE CaseId = :caseId
        ];

        return new CaseContext(c, subscriptions, milestones);
    }

    public class CaseContext {
        @AuraEnabled
        public Case caseRecord;
        @AuraEnabled
        public List<Subscription__c> subscriptions;
        @AuraEnabled
        public List<CaseMilestone> milestones;

        public CaseContext(Case caseRecord, List<Subscription__c> subscriptions, List<CaseMilestone> milestones) {
            this.caseRecord = caseRecord;
            this.subscriptions = subscriptions;
            this.milestones = milestones;
        }
    }
}
