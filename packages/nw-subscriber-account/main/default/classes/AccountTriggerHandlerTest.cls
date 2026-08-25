@isTest
private class AccountTriggerHandlerTest {

    @isTest
    static void testDefaultsToHouseholdRecordTypeWhenIndustryNotSet() {
        Account acct = new Account(Name = 'Rivera Family');

        Test.startTest();
        insert acct;
        Test.stopTest();

        Account inserted = [SELECT RecordType.DeveloperName FROM Account WHERE Id = :acct.Id];
        System.assertEquals('Household', inserted.RecordType.DeveloperName);
    }

    @isTest
    static void testDefaultsToBusinessRecordTypeWhenIndustryIsTelecommunications() {
        Account acct = new Account(Name = 'Sierra Logistics Co', Industry = 'Telecommunications');

        Test.startTest();
        insert acct;
        Test.stopTest();

        Account inserted = [SELECT RecordType.DeveloperName FROM Account WHERE Id = :acct.Id];
        System.assertEquals('Business', inserted.RecordType.DeveloperName);
    }

    @isTest
    static void testDoesNotOverrideExplicitlySetRecordType() {
        Id businessRtId = Schema.SObjectType.Account.getRecordTypeInfosByDeveloperName().get('Business').getRecordTypeId();
        Account acct = new Account(Name = 'Explicit RT Co', RecordTypeId = businessRtId);

        Test.startTest();
        insert acct;
        Test.stopTest();

        Account inserted = [SELECT RecordType.DeveloperName FROM Account WHERE Id = :acct.Id];
        System.assertEquals('Business', inserted.RecordType.DeveloperName);
    }
}
