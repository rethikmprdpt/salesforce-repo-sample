public class WorkOrderTriggerHandler extends TriggerHandler {

    private static final String COMPLETED_STATUS = 'Completed';

    protected override SObjectType getSObjectType() {
        return WorkOrder.SObjectType;
    }

    protected override void afterUpdate(Map<Id, SObject> oldMap) {
        List<Case> casesToClose = new List<Case>();
        for (SObject sObj : newRecords) {
            WorkOrder wo = (WorkOrder) sObj;
            WorkOrder oldWo = (WorkOrder) oldMap.get(wo.Id);
            if (wo.Status == COMPLETED_STATUS && oldWo.Status != COMPLETED_STATUS && wo.Related_Case__c != null) {
                casesToClose.add(new Case(Id = wo.Related_Case__c, Status = 'Closed'));
            }
        }
        if (!casesToClose.isEmpty()) {
            update casesToClose;
        }
    }
}
