@isTest
private class EntitlementAssignmentServiceTest {

    @isTest
    static void testAssignEntitlementsCreatesEntitlementAndLinksCase() {
        Account acct = TestDataFactory.createAccount('Entitlement Test Household', null, true);
        Case c = new Case(AccountId = acct.Id, Subject = 'No signal on broadband');

        Test.startTest();
        insert c;
        Test.stopTest();

        Case updated = [SELECT EntitlementId, Entitlement.Name FROM Case WHERE Id = :c.Id];
        System.assertNotEquals(null, updated.EntitlementId, 'a new Case should be assigned an Entitlement');
        System.assertEquals('Standard Care SLA', updated.Entitlement.Name);
    }

    @isTest
    static void testSecondCaseOnSameAccountReusesExistingEntitlement() {
        Account acct = TestDataFactory.createAccount('Reuse Entitlement Household', null, true);
        Case firstCase = new Case(AccountId = acct.Id, Subject = 'First issue');
        insert firstCase;

        Case secondCase = new Case(AccountId = acct.Id, Subject = 'Second issue');
        Test.startTest();
        insert secondCase;
        Test.stopTest();

        Case first = [SELECT EntitlementId FROM Case WHERE Id = :firstCase.Id];
        Case second = [SELECT EntitlementId FROM Case WHERE Id = :secondCase.Id];
        System.assertEquals(first.EntitlementId, second.EntitlementId, 'both cases on the same account should share one Entitlement');
        System.assertEquals(1, [SELECT COUNT() FROM Entitlement WHERE AccountId = :acct.Id]);
    }
}
