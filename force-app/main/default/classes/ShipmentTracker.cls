public without sharing class ShipmentTracker implements Schedulable {
    public void execute(SchedulableContext sc) {
        List<Order> orders = [
            SELECT OrderNumber, Account.Name, EffectiveDate 
            FROM Order 
            WHERE Status NOT IN ('Shipped', 'Cancelled', 'Draft')
            LIMIT 1000
        ];

        if (orders.isEmpty()) {
            return;
        }

        List<TrexAI__Refund__c> pendingRefunds = getPendingRefunds();
        sendEmail(orders, pendingRefunds);
    }

    public List<TrexAI__Refund__c> getPendingRefunds() {
        return [
            SELECT Name, TrexAI__Order_Number__c, TrexAI__Amount__c, TrexAI__Status__c 
            FROM TrexAI__Refund__c 
            WHERE TrexAI__Status__c = 'Pending'
            LIMIT 1000
        ];
    }

    private void sendEmail(List<Order> orders, List<TrexAI__Refund__c> pendingRefunds) {
        Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
        String userEmail = UserInfo.getUserEmail();
        mail.setToAddresses(new String[] { userEmail });
        mail.setSubject('Daily Shipment Tracking Summary');

        String body = '<h1>Shipment Tracking Summary</h1>';
        
        // Orders Section
        body += '<h2>Pending Shipments</h2>';
        body += '<p>The following orders are pending shipment:</p>';
        body += '<table border="1" style="border-collapse: collapse;">';
        body += '<thead><tr><th>Order Number</th><th>Account Name</th><th>Effective Date</th></tr></thead>';
        body += '<tbody>';

        for (Order ord : orders) {
            String accountName = ord.Account != null ? ord.Account.Name : 'N/A';
            String effectiveDate = ord.EffectiveDate != null ? ord.EffectiveDate.format() : 'N/A';
            body += '<tr>';
            body += '<td>' + ord.OrderNumber + '</td>';
            body += '<td>' + accountName + '</td>';
            body += '<td>' + effectiveDate + '</td>';
            body += '</tr>';
        }

        body += '</tbody></table>';

        // Refunds Section
        if (!pendingRefunds.isEmpty()) {
            body += '<h2>Pending Refunds</h2>';
            body += '<p>The following refunds are pending approval:</p>';
            body += '<table border="1" style="border-collapse: collapse;">';
            body += '<thead><tr><th>Refund Name</th><th>Order Number</th><th>Amount</th><th>Status</th></tr></thead>';
            body += '<tbody>';

            for (TrexAI__Refund__c ref : pendingRefunds) {
                body += '<tr>';
                body += '<td>' + ref.Name + '</td>';
                body += '<td>' + ref.TrexAI__Order_Number__c + '</td>';
                body += '<td>' + ref.TrexAI__Amount__c + '</td>';
                body += '<td>' + ref.TrexAI__Status__c + '</td>';
                body += '</tr>';
            }
            body += '</tbody></table>';
        }
        
        mail.setHtmlBody(body);
        List<Messaging.SendEmailResult> results = Messaging.sendEmail(new Messaging.SingleEmailMessage[] { mail });
        for (Messaging.SendEmailResult res : results) {
            if (!res.isSuccess()) {
                System.debug('Email failed: ' + res.getErrors()[0].getMessage());
            } else {
                System.debug('Email sent successfully');
            }
        }
    }
}
