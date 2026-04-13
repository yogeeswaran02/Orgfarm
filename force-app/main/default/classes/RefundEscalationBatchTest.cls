@isTest
private class RefundEscalationBatchTest {
    
    @isTest
    static void testBatchEscalation() {
        // Create records that should be escalated (Pending, Not Escalated, > 7 days old)
        TrexAI__Refund__c refundToEscalate = new TrexAI__Refund__c(
            TrexAI__Status__c = 'Pending',
            TrexAI__Escalated__c = false,
            TrexAI__Order_Number__c = 'ORD-001',
            TrexAI__Amount__c = 100
        );
        insert refundToEscalate;
        
        // Set CreatedDate to 8 days ago
        DateTime eightDaysAgo = DateTime.now().addDays(-8);
        Test.setCreatedDate(refundToEscalate.Id, eightDaysAgo);

        // Create records that should NOT be escalated (Status not Pending)
        TrexAI__Refund__c refundWrongStatus = new TrexAI__Refund__c(
            TrexAI__Status__c = 'Completed',
            TrexAI__Escalated__c = false,
            TrexAI__Order_Number__c = 'ORD-002',
            TrexAI__Amount__c = 200
        );
        insert refundWrongStatus;

        // Create records that should NOT be escalated (Already escalated)
        TrexAI__Refund__c refundAlreadyEscalated = new TrexAI__Refund__c(
            TrexAI__Status__c = 'Pending',
            TrexAI__Escalated__c = true,
            TrexAI__Order_Number__c = 'ORD-003',
            TrexAI__Amount__c = 300
        );
        insert refundAlreadyEscalated;

        // Create records that should NOT be escalated (Recent)
        TrexAI__Refund__c refundRecent = new TrexAI__Refund__c(
            TrexAI__Status__c = 'Pending',
            TrexAI__Escalated__c = false,
            TrexAI__Order_Number__c = 'ORD-004',
            TrexAI__Amount__c = 400
        );
        insert refundRecent;

        Test.startTest();
        RefundEscalationBatch batch = new RefundEscalationBatch();
        Database.executeBatch(batch);
        Test.stopTest();

        // Verify results
        TrexAI__Refund__c result1 = [SELECT TrexAI__Escalated__c FROM TrexAI__Refund__c WHERE Id = :refundToEscalate.Id];
        System.assertEquals(true, result1.TrexAI__Escalated__c, 'Refund should have been escalated');

        TrexAI__Refund__c result2 = [SELECT TrexAI__Escalated__c FROM TrexAI__Refund__c WHERE Id = :refundWrongStatus.Id];
        System.assertEquals(false, result2.TrexAI__Escalated__c, 'Completed refund should not be escalated');

        TrexAI__Refund__c result4 = [SELECT TrexAI__Escalated__c FROM TrexAI__Refund__c WHERE Id = :refundRecent.Id];
        System.assertEquals(false, result4.TrexAI__Escalated__c, 'Recent refund should not be escalated');
    }
}
