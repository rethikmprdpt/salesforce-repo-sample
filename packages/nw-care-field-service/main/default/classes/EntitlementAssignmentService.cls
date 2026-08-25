/**
 * Assigns each new Case's Account an Entitlement tied to the Standard_Care_SLA
 * EntitlementProcess, creating that Entitlement on first use per Account. Called from
 * CaseTriggerHandler.afterInsert().
 */
public without sharing class EntitlementAssignmentService {

    private static final String SLA_NAME = 'Standard Care SLA';

    public static void assignEntitlements(List<Case> cases) {
        Set<Id> accountIds = new Set<Id>();
        for (Case c : cases) {
            if (c.AccountId != null) {
                accountIds.add(c.AccountId);
            }
        }
        if (accountIds.isEmpty()) {
            return;
        }

        Map<Id, Entitlement> entitlementByAccountId = getOrCreateEntitlements(accountIds);

        List<Case> toUpdate = new List<Case>();
        for (Case c : cases) {
            Entitlement ent = c.AccountId != null ? entitlementByAccountId.get(c.AccountId) : null;
            if (ent != null && c.EntitlementId == null) {
                toUpdate.add(new Case(Id = c.Id, EntitlementId = ent.Id));
            }
        }
        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }
    }

    private static Map<Id, Entitlement> getOrCreateEntitlements(Set<Id> accountIds) {
        Map<Id, Entitlement> entitlementByAccountId = new Map<Id, Entitlement>();
        for (Entitlement ent : [SELECT Id, AccountId FROM Entitlement WHERE AccountId IN :accountIds AND Name = :SLA_NAME]) {
            entitlementByAccountId.put(ent.AccountId, ent);
        }

        Set<Id> accountsNeedingEntitlement = new Set<Id>(accountIds);
        accountsNeedingEntitlement.removeAll(entitlementByAccountId.keySet());
        if (accountsNeedingEntitlement.isEmpty()) {
            return entitlementByAccountId;
        }

        // Guard clause: a scratch/test org may not have Standard_Care_SLA active yet. Fall back
        // to a plain Entitlement with no linked process rather than failing Case insertion.
        List<EntitlementProcess> processes = [SELECT Id FROM EntitlementProcess WHERE Name = :SLA_NAME AND IsActive = true LIMIT 1];
        Id slaProcessId = processes.isEmpty() ? null : processes[0].Id;

        List<Entitlement> newEntitlements = new List<Entitlement>();
        for (Id accountId : accountsNeedingEntitlement) {
            newEntitlements.add(new Entitlement(
                Name = SLA_NAME,
                AccountId = accountId,
                StartDate = Date.today(),
                SlaProcessId = slaProcessId
            ));
        }
        insert newEntitlements;

        for (Entitlement ent : newEntitlements) {
            entitlementByAccountId.put(ent.AccountId, ent);
        }
        return entitlementByAccountId;
    }
}
