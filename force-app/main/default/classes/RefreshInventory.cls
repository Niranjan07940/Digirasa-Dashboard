public with sharing class RefreshInventory {
    public static void refreshInventory(){
        List<Inventory__c> inventory=[select id from Inventory__c];
        delete inventory;
    }
}