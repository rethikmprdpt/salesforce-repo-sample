public class CaseTriggerHandler extends TriggerHandler {

    protected override SObjectType getSObjectType() {
        return Case.SObjectType;
    }

    protected override void afterInsert() {
        List<Case> cases = (List<Case>) newRecords;
        EntitlementAssignmentService.assignEntitlements(cases);
        correlateToOpenOutages(cases);
    }

    protected override void afterUpdate(Map<Id, SObject> oldMap) {
        createWorkOrdersForTruckRolls((List<Case>) newRecords, oldMap);
    }

    private void correlateToOpenOutages(List<Case> cases) {
        List<Service_Outage__c> openOutages = [SELECT Id, Affected_Area__c FROM Service_Outage__c WHERE Status__c != 'Resolved'];
        if (openOutages.isEmpty()) {
            return;
        }

        // Simple heuristic correlation: match the Case Description against an open outage's
        // Affected_Area__c text. Real fault correlation would use network topology, not text.
        List<Case> toUpdate = new List<Case>();
        for (Case c : cases) {
            if (c.Related_Outage__c != null || String.isBlank(c.Description)) {
                continue;
            }
            String descriptionLower = c.Description.toLowerCase();
            for (Service_Outage__c outage : openOutages) {
                if (String.isNotBlank(outage.Affected_Area__c) && descriptionLower.contains(outage.Affected_Area__c.toLowerCase())) {
                    toUpdate.add(new Case(Id = c.Id, Related_Outage__c = outage.Id));
                    break;
                }
            }
        }
        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }
    }

    private void createWorkOrdersForTruckRolls(List<Case> cases, Map<Id, SObject> oldMap) {
        Map<Id, Case> casesNeedingTruckRoll = new Map<Id, Case>();
        for (Case c : cases) {
            Case oldCase = (Case) oldMap.get(c.Id);
            if (c.Truck_Roll_Required__c && !oldCase.Truck_Roll_Required__c) {
                casesNeedingTruckRoll.put(c.Id, c);
            }
        }
        if (casesNeedingTruckRoll.isEmpty()) {
            return;
        }

        Set<Id> caseIdsWithExistingWorkOrder = new Set<Id>();
        for (WorkOrder wo : [SELECT Related_Case__c FROM WorkOrder WHERE Related_Case__c IN :casesNeedingTruckRoll.keySet()]) {
            caseIdsWithExistingWorkOrder.add(wo.Related_Case__c);
        }

        List<WorkOrder> newWorkOrders = new List<WorkOrder>();
        for (Case c : casesNeedingTruckRoll.values()) {
            if (caseIdsWithExistingWorkOrder.contains(c.Id)) {
                continue;
            }
            newWorkOrders.add(new WorkOrder(
                AccountId = c.AccountId,
                Related_Case__c = c.Id,
                Truck_Roll_Reason__c = 'Escalated from Case ' + c.CaseNumber,
                Status = 'New'
            ));
        }
        if (!newWorkOrders.isEmpty()) {
            insert newWorkOrders;
        }
    }
}
