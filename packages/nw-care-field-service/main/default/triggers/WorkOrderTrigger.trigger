trigger WorkOrderTrigger on WorkOrder (after update) {
    TriggerDispatcher.run(new WorkOrderTriggerHandler());
}
