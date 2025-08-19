public with sharing class GetTotalInventory {

    
    @AuraEnabled
    public static Map<String,Object> getInventory() {
        

        Set<Integer> existingInvIds = new Set<Integer>();
        List<Inventory__c> ids=[select inventoryId__c,Name from Inventory__c];
        for(Inventory__c inv:ids){
            existingInvIds.add(inv.inventoryId__c.intValue());
        }
        String token=GetAccessToken.getAccessToken();
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('callout:Digirasa/inventory/getInventory');
        request.setHeader('Content-Type','application/json');
        request.setHeader('Authorization', 'bearer ' + token);
        request.setMethod('GET');
        HttpResponse response = http.send(request);
        InventoryResponse res = (InventoryResponse) JSON.deserialize(response.getBody(), InventoryResponse.class);
        RefreshInventory.refreshInventory();
        List<Inventory__c> orderInventoryToInsert = new List<Inventory__c>();
        for(InventoryItem item:res.data){
            // if(!existingInvIds.contains(Integer.valueOf(item.id))){
                Inventory__c inv=new Inventory__c();
                inv.inventoryId__c=item.id;
                inv.inventoryName__c=item.name;
                inv.price__c=item.price;
                inv.quantity__c=item.quantity;
                inv.uomName__c=item.uomName;
                inv.criticalThreshold__c=item.criticalThresholdValue;
                inv.warningThreshold__c=item.warningThresholdValue;
                inv.expiryDate__c=Date.valueOf(item.expiryDate);
                inv.BatchNumber__c=item.batchNumber;
                orderInventoryToInsert.add(inv);
            // }
        }
        insert orderInventoryToInsert;
    Map<String,Object> results= new Map<String,Object>();
        // Total Inventory Count and Quantity
    List<AggregateResult> basicStats = [SELECT COUNT(Id) totalItems, SUM(Quantity__c) totalQuantity FROM Inventory__c];
    results.put('totalItems', basicStats[0].get('totalItems'));
    results.put('totalQuantity', basicStats[0].get('totalQuantity'));
     



    // Get low stock item count
    List<Inventory__c> allItems = [SELECT inventoryId__c, inventoryName__c, quantity__c,uomName__c,expiryDate__c,price__c, warningThreshold__c,criticalThreshold__c,BatchNumber__c FROM Inventory__c];

    List<AggregateResult> outOfStock = [SELECT COUNT(Id) outStock FROM Inventory__c WHERE Quantity__c = 0];
    results.put('outOfStock', outOfStock[0].get('outStock'));
    List<Inventory__c> outOfStockItems = [SELECT inventoryId__c, inventoryName__c, quantity__c,uomName__c,expiryDate__c,price__c, warningThreshold__c,criticalThreshold__c FROM Inventory__c WHERE Quantity__c <= 0];
    results.put('outOfStockItems', outOfStockItems);

List<Inventory__c> lowStockItems = new List<Inventory__c>();
List<Inventory__c> criticalStockItems = new List<Inventory__c>();
List<Inventory__c> normalStockItems = new List<Inventory__c>();
for (Inventory__c item : allItems) {
    if (item.Quantity__c <= 0) {
        // Already handled in separate list; skip or continue
        continue;
    } else if (item.Quantity__c < item.CriticalThreshold__c) {
        criticalStockItems.add(item);
    } else if (item.Quantity__c < item.WarningThreshold__c) {
        lowStockItems.add(item);
    } else {
        normalStockItems.add(item);
    }
}
results.put('allItems', allItems);
results.put('normalStockItems', normalStockItems);
results.put('normalStockCount', normalStockItems.size());
results.put('lowStockItems', lowStockItems);
results.put('lowStockCount', lowStockItems.size());
results.put('criticalStockItems', criticalStockItems);
results.put('criticalStockCount', criticalStockItems.size());


// 1. Get the count of expired items (older than 30 days)
List<AggregateResult> expiredAgg = [
    SELECT COUNT(Id) expiredCount
    FROM Inventory__c
    WHERE ExpiryDate__c < :System.today()
];
results.put('expiredItemsCount', expiredAgg[0].get('expiredCount'));

// 2. Get the list of expired items
List<Inventory__c> expiredItems = [
    SELECT  inventoryId__c,inventoryName__c,quantity__c,expiryDate__c
    FROM Inventory__c
    WHERE ExpiryDate__c < :System.today()
    ORDER BY ExpiryDate__c ASC];
results.put('expiredItems', expiredItems);

    
    // Recent Items (Last 3 days)
    Datetime threeDaysAgo = System.now().addDays(-3);
    List<Inventory__c> recentItems = [SELECT Id, Name,inventoryName__c, CreatedDate, Quantity__c, Price__c FROM Inventory__c WHERE CreatedDate >= last_n_days:3 ORDER BY CreatedDate DESC];
    results.put('recentInventoryItems', recentItems);
    // Total value of recent items (computed in Apex)
    Decimal recentValue = 0;
    for (Inventory__c item : recentItems) {
        recentValue += item.Quantity__c * item.Price__c;
    }
    results.put('recentInventoryValue', recentValue);
   
   // Set how many past months you want to show
Integer n = 6;
Date startDate = System.today().addMonths(-n + 1); // Include current month

// SOQL: Group by month and sum price
List<AggregateResult> monthlyInventory = [
    SELECT 
        CALENDAR_YEAR(CreatedDate) yearVal,
        CALENDAR_MONTH(CreatedDate) monthVal,
        SUM(price__c) totalValue
    FROM Inventory__c
    WHERE CreatedDate >= :startDate
    GROUP BY CALENDAR_YEAR(CreatedDate), CALENDAR_MONTH(CreatedDate)
    ORDER BY CALENDAR_YEAR(CreatedDate), CALENDAR_MONTH(CreatedDate)
];

// Month name mapping
Map<Integer, String> monthMap = new Map<Integer, String>{
    1 => 'Jan', 2 => 'Feb', 3 => 'Mar', 4 => 'Apr',
    5 => 'May', 6 => 'Jun', 7 => 'Jul', 8 => 'Aug',
    9 => 'Sep', 10 => 'Oct', 11 => 'Nov', 12 => 'Dec'
};

// Convert query result into lookup map for easy access
Map<String, Decimal> inventoryDataMap = new Map<String, Decimal>();
for (AggregateResult ar : monthlyInventory) {
    Integer m = (Integer) ar.get('monthVal');
    Integer y = (Integer) ar.get('yearVal');
    Decimal value = (Decimal) ar.get('totalValue');
    inventoryDataMap.put(m + '-' + y, value);
}

// Build final chart labels and values
List<String> inventoryMonthLabels = new List<String>();
List<Decimal> inventoryValues = new List<Decimal>();

Date loopDate = Date.today().toStartOfMonth().addMonths(-n + 1);
for (Integer i = 0; i < n; i++) {
    Integer m = loopDate.month();
    Integer y = loopDate.year();
    String key = m + '-' + y;

    inventoryMonthLabels.add(monthMap.get(m) + ' ' + String.valueOf(y));
    inventoryValues.add(inventoryDataMap.containsKey(key) ? inventoryDataMap.get(key) : 0);
    
    loopDate = loopDate.addMonths(1);
}

// Final result map
results.put('inventoryMonthLabels', inventoryMonthLabels);
results.put('inventoryValues', inventoryValues);


System.debug(results);


    return results;
}
    
    
        

    public class InventoryResponse {
        public List<InventoryItem> data;
    }

    public class InventoryItem {
        @AuraEnabled public  Double id;
        @AuraEnabled public String name;
        @AuraEnabled public String description;
        @AuraEnabled public Double quantity;
        @AuraEnabled public Double price;
        @AuraEnabled public String uomName;
        @AuraEnabled public String expiryDate;
        @AuraEnabled public Double warningThresholdValue;
        @AuraEnabled public Double criticalThresholdValue;
        @AuraEnabled public String batchNumber;
    }

    
    @AuraEnabled
    public static KitchenData getStockExists() {
        String token=GetAccessToken.getAccessToken();
        Http http = new Http();
        HttpRequest request = new HttpRequest();
        request.setEndpoint('callout:Digirasa/inventory/kitchenDashboard');
        request.setHeader('Content-Type','application/json');
        request.setHeader('Authorization', 'bearer ' + token);
        request.setMethod('GET');
        HttpResponse response = http.send(request);
        System.debug(response.getStatusCode());
        System.debug(response.getBody());
        if (response.getStatusCode() == 200) {
            KitchenResponse res = (KitchenResponse) JSON.deserialize(response.getBody(), KitchenResponse.class);
            return res.data; 
        }
        return null;
    }

    public class KitchenResponse {
        public KitchenData data;
    }

    public class KitchenData {
        @AuraEnabled public List<StockItem> outOfStock;
        @AuraEnabled public List<StockItem> lowStock;
    }

    public class StockItem {
        @AuraEnabled public String name;
        @AuraEnabled public Double quantity;
        @AuraEnabled public String uom;
    }
}