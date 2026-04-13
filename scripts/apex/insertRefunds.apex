List<TrexAI__Refund__c> refunds = new List<TrexAI__Refund__c>();
for (Integer i = 0; i < 100; i++) {
    TrexAI__Refund__c r = new TrexAI__Refund__c();
    if (i < 40) {
        r.TrexAI__Status__c = 'Pending';
    } else {
        r.TrexAI__Status__c = 'Completed';
    }
    // Amount between 10.00 and 500.00
    r.TrexAI__Amount__c = (Math.random() * 490.00) + 10.00;
    // Sequential strings starting from 'ORD-5000'
    r.TrexAI__Order_Number__c = 'ORD-' + (5000 + i);
    refunds.add(r);
}
insert refunds;
System.debug('Inserted 100 TrexAI__Refund__c records.');
