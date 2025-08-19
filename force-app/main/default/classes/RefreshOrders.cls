public with sharing class RefreshOrders {
    public static void refreshOrders(){
        List<OrderItem__c> orderItem=[select id from OrderItem__c];
        if (!orderItem.isEmpty()) {
            delete orderItem;
        }
        List<Order__c> orders=[select id from Order__c];
        if (!orders.isEmpty()) {
            delete orders;
        }
        System.debug('deleting');
    }
}