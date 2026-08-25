public class AccountTriggerHandler extends TriggerHandler {

    private static final String INDUSTRY_BUSINESS_HINT = 'Telecommunications';

    protected override SObjectType getSObjectType() {
        return Account.SObjectType;
    }

    protected override void beforeInsert() {
        Id householdRecordTypeId = recordTypeId('Household');
        Id businessRecordTypeId = recordTypeId('Business');

        for (SObject sObj : newRecords) {
            Account acct = (Account) sObj;
            if (acct.RecordTypeId != null) {
                continue;
            }
            // Heuristic default: an Account explicitly tagged with our Industry hint is a
            // Business account; everything else defaults to Household (the common case).
            acct.RecordTypeId = (acct.Industry == INDUSTRY_BUSINESS_HINT && businessRecordTypeId != null)
                ? businessRecordTypeId
                : householdRecordTypeId;
        }
    }

    private Id recordTypeId(String developerName) {
        Map<String, Schema.RecordTypeInfo> rtInfoByDevName = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();
        return rtInfoByDevName.containsKey(developerName) ? rtInfoByDevName.get(developerName).getRecordTypeId() : null;
    }
}
