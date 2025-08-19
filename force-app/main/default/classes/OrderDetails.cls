public with sharing class OrderDetails {
    @AuraEnabled
    public static Map<String,Object> getOrderDetails() {
        Map<String,Object> results = new Map<String,Object>();

        List<Order__c> orderDetails=[select OrderNumber__c,OrderCost__c,OrderStatus__c,OrderType__c,userEmail__c,userName__c,userNumber__c,OrderDate__c from Order__c];
        results.put('orderDetails', orderDetails);
        return results;
    }
    @AuraEnabled
    public static List<Order__c> getFilteredOrders(Date fromDate, Date toDate) {
        return [
            SELECT Id, OrderNumber__c, OrderDate__c, OrderStatus__c, OrderType__c,
                   userName__c, userEmail__c, userNumber__c
            FROM Order__c
            WHERE OrderDate__c >= :fromDate AND OrderDate__c <= :toDate
            ORDER BY OrderDate__c DESC
        ];
    }
    
}