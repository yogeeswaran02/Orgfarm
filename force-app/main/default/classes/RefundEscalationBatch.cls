public without sharing class RefundEscalationBatch implements Database.Batchable<sObject> {
    
    public Database.QueryLocator start(Database.BatchableContext bc) {
        return Database.getQueryLocator(
            'SELECT Id FROM TrexAI__Refund__c ' +
            'WHERE TrexAI__Status__c = \'Pending\' ' +
            'AND TrexAI__Escalated__c = false ' +
            'AND CreatedDate < LAST_N_DAYS:7'
        );
    }

    public void execute(Database.BatchableContext bc, List<TrexAI__Refund__c> scope) {
        for (TrexAI__Refund__c refund : scope) {
            refund.TrexAI__Escalated__c = true;
        }
        update scope;
    }

    public void finish(Database.BatchableContext bc) {
        System.debug('RefundEscalationBatch finished.');
    }
}
