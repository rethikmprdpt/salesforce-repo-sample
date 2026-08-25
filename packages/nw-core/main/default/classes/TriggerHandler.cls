/**
 * Base class for the repo-wide trigger-handler pattern. Every nw-* trigger is a one-liner
 * that calls TriggerDispatcher.run(new <Object>TriggerHandler()); this class does the
 * bulkified dispatch, the Trigger_Setting__mdt kill switch, and a recursion guard subclasses
 * can opt into via hasAlreadyProcessed().
 */
public abstract class TriggerHandler {

    @TestVisible
    private static Set<SObjectType> bypassedInTest = new Set<SObjectType>();

    private static Set<Id> processedRecords = new Set<Id>();

    protected List<SObject> newRecords;
    protected Map<Id, SObject> newRecordsMap;
    protected List<SObject> oldRecords;
    protected Map<Id, SObject> oldRecordsMap;
    protected System.TriggerOperation operationType;

    private Boolean isTriggerExecuting;

    public TriggerHandler() {
        this.isTriggerExecuting = Trigger.isExecuting;
        if (this.isTriggerExecuting) {
            this.newRecords = Trigger.new;
            this.newRecordsMap = Trigger.newMap;
            this.oldRecords = Trigger.old;
            this.oldRecordsMap = Trigger.oldMap;
            this.operationType = Trigger.operationType;
        }
    }

    public virtual void run() {
        if (!this.isTriggerExecuting) {
            return;
        }

        SObjectType sObjType = this.getSObjectType();
        if (bypassedInTest.contains(sObjType) || !isTriggerEnabled(sObjType)) {
            return;
        }

        switch on this.operationType {
            when BEFORE_INSERT {
                this.beforeInsert();
            }
            when BEFORE_UPDATE {
                this.beforeUpdate(this.oldRecordsMap);
            }
            when BEFORE_DELETE {
                this.beforeDelete(this.oldRecordsMap);
            }
            when AFTER_INSERT {
                this.afterInsert();
            }
            when AFTER_UPDATE {
                this.afterUpdate(this.oldRecordsMap);
            }
            when AFTER_DELETE {
                this.afterDelete(this.oldRecordsMap);
            }
            when AFTER_UNDELETE {
                this.afterUndelete();
            }
        }
    }

    /** Subclasses declare which SObject they dispatch for, e.g. `return Account.SObjectType;` */
    protected abstract SObjectType getSObjectType();

    protected virtual void beforeInsert() {
    }

    protected virtual void beforeUpdate(Map<Id, SObject> oldMap) {
    }

    protected virtual void beforeDelete(Map<Id, SObject> oldMap) {
    }

    protected virtual void afterInsert() {
    }

    protected virtual void afterUpdate(Map<Id, SObject> oldMap) {
    }

    protected virtual void afterDelete(Map<Id, SObject> oldMap) {
    }

    protected virtual void afterUndelete() {
    }

    /**
     * Opt-in recursion guard for handlers that re-trigger themselves within one transaction
     * (e.g. an afterUpdate that updates a related record which fires this same trigger again).
     * Returns true if this record id has already been passed through this method once before
     * in the current transaction.
     */
    protected Boolean hasAlreadyProcessed(Id recordId) {
        if (recordId == null) {
            return false;
        }
        if (processedRecords.contains(recordId)) {
            return true;
        }
        processedRecords.add(recordId);
        return false;
    }

    @TestVisible
    private static Boolean isTriggerEnabled(SObjectType sObjType) {
        String objectApiName = sObjType.getDescribe().getName();
        Trigger_Setting__mdt setting = Trigger_Setting__mdt.getInstance(objectApiName);
        return setting == null ? true : setting.Is_Enabled__c;
    }

    /** Test-only bypass: real Trigger_Setting__mdt rows can't be DML'd at runtime. See TestDataFactory.bypassTrigger. */
    @TestVisible
    private static void bypass(SObjectType sObjType) {
        bypassedInTest.add(sObjType);
    }

    @TestVisible
    private static void clearBypass(SObjectType sObjType) {
        bypassedInTest.remove(sObjType);
    }

    /** Test-only: simulate trigger context for a handler instantiated outside of a real trigger. */
    @TestVisible
    protected void forceTriggerContext(
        Boolean isExecuting,
        List<SObject> newRecords,
        Map<Id, SObject> newRecordsMap,
        List<SObject> oldRecords,
        Map<Id, SObject> oldRecordsMap,
        System.TriggerOperation operationType
    ) {
        this.isTriggerExecuting = isExecuting;
        this.newRecords = newRecords;
        this.newRecordsMap = newRecordsMap;
        this.oldRecords = oldRecords;
        this.oldRecordsMap = oldRecordsMap;
        this.operationType = operationType;
    }
}
