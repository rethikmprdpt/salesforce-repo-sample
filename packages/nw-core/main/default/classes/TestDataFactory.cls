/**
 * Shared test data builders reused by every nw-* package's test classes. Keep this class
 * dependency-free of any single feature package (nw-core only) so it can sit below all of
 * them in the dependency graph.
 */
@isTest
public class TestDataFactory {

    public static Account createAccount(String name, String recordTypeDeveloperName) {
        return createAccount(name, recordTypeDeveloperName, true);
    }

    public static Account createAccount(String name, String recordTypeDeveloperName, Boolean doInsert) {
        Account acct = new Account(Name = name);

        if (String.isNotBlank(recordTypeDeveloperName)) {
            Map<String, Schema.RecordTypeInfo> rtInfoByDevName = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName();
            if (rtInfoByDevName.containsKey(recordTypeDeveloperName)) {
                acct.RecordTypeId = rtInfoByDevName.get(recordTypeDeveloperName).getRecordTypeId();
            }
        }

        if (doInsert) {
            insert acct;
        }
        return acct;
    }

    public static List<Account> createAccounts(Integer count) {
        return createAccounts(count, true);
    }

    public static List<Account> createAccounts(Integer count, Boolean doInsert) {
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < count; i++) {
            accounts.add(new Account(Name = 'Test Household ' + i));
        }
        if (doInsert) {
            insert accounts;
        }
        return accounts;
    }

    /**
     * Real orgs cannot DML Custom Metadata Type records at runtime, so a test can't flip a
     * Trigger_Setting__mdt row. Instead this calls into TriggerHandler's in-memory,
     * @TestVisible bypass set, which TriggerHandler.run() also checks. Bypass is
     * process-scoped for the rest of the test transaction -- call clearBypass in a `finally`
     * (or at the top of the next test method) if later assertions in the same test need that
     * SObject's trigger active again.
     */
    public static void bypassTrigger(SObjectType sObjType) {
        TriggerHandler.bypass(sObjType);
    }

    public static void clearBypass(SObjectType sObjType) {
        TriggerHandler.clearBypass(sObjType);
    }
}
