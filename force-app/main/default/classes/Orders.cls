public with sharing class Orders {
    
    @AuraEnabled
    public static Map<String,Object> getOrders() {

        
        List<OrderWrapper> orderList = new List<OrderWrapper>();

        Set<Integer> existingOrderIds = new Set<Integer>();        
        List<Order__c> conorde=[select OrderId__c,Name from Order__c];
        for(Order__c records:conorde){
            existingOrderIds.add(records.OrderId__c.intValue());
        }

        String token = GetAccessToken.getAccessToken();

        Http http = new Http();
        HttpRequest request = new HttpRequest(); 
        request.setEndpoint('callout:Digirasa/orders/');
        request.setHeader('Content-Type', 'application/json');
        request.setHeader('Authorization', 'Bearer ' + token);
        request.setMethod('GET');

        HttpResponse response = http.send(request);
        System.debug('Response Code: ' + response.getStatusCode());
        System.debug('Response Body: ' + response.getBody());

        if (response.getStatusCode() == 200) {
            try {
            orderList = (List<OrderWrapper>) JSON.deserialize(response.getBody(), List<OrderWrapper>.class);
            } catch (Exception e) {
                System.debug('Deserialization failed: ' + e.getMessage());
            }
        } 
        else {
            System.debug('Failed to fetch orders: ' + response.getBody());
        }

        RefreshOrders.refreshOrders();

        List<Order__c> orderListToInsert = new List<Order__c>();
        List<OrderItem__c> itemListtoInsert = new List<OrderItem__c>();
        for(OrderWrapper orders : orderList) {
            // if(!existingOrderIds.contains(orders.id)){
                Order__c order = new Order__c();
                order.OrderId__c=orders.id;
                order.OrderNumber__c=orders.orderNumber;
                order.OrderStatus__c=orders.orderStatus;
                order.OrderStatus__c=orders.orderStatus;
                order.OrderType__c=orders.orderType;
                order.OrderDate__c = Date.valueOf(orders.orderDate);
                order.OrderCreated__c=orders.created_at;
                order.OrderCost__c=orders.orderCost.totalAmount;
                order.userName__c=orders.orderUserInformation.name;
                order.userNumber__c=orders.orderUserInformation.mobileNumber;
                order.userEmail__c=orders.orderUserInformation.emailID;             
                orderListToInsert.add(order);
                for(OrderItem item : orders.orderItems){
                    OrderItem__c orderItem = new OrderItem__c();
                    orderItem.orderId__c=order.OrderId__c;
                    orderItem.itemCreated__c=Date.valueOf(orders.orderDate);
                    orderItem.itemId__c=item.id;
                    orderItem.itemName__c=item.itemName;
                    orderItem.itemPrice__c=item.price; 
                    orderItem.itemQuantity__c=item.quantity;   
                    itemListtoInsert.add(orderItem);
                }               
            // }
        }
        if(orderListToInsert.size()>0){
            insert orderListToInsert;
        }if(itemListtoInsert.size()>0){
            insert itemListtoInsert;
            
        }
        Map<String,Object> results = new Map<String,Object>();

        // Total Revenue
        AggregateResult[] totalRevenueResult = [SELECT SUM(OrderCost__c) totalRevenue FROM Order__c WHERE OrderStatus__c = 'Delivered'];
        results.put('totalRevenue', totalRevenueResult[0].get('totalRevenue'));
        // Revenue Last Week
        AggregateResult[] lastWeekRevenue = [SELECT SUM(OrderCost__c) weeklyRevenue FROM Order__c WHERE OrderStatus__c = 'Delivered' AND OrderDate__c = LAST_WEEK];
        results.put('weeklyRevenue', lastWeekRevenue[0].get('weeklyRevenue'));
        
        // Revenue Last Month
        AggregateResult[] lastMonthRevenue = [SELECT SUM(OrderCost__c) monthlyRevenue FROM Order__c WHERE OrderStatus__c = 'Delivered' AND OrderDate__c = LAST_MONTH];
        results.put('monthlyRevenue', lastMonthRevenue[0].get('monthlyRevenue'));
        // Total Delivered Orders
        AggregateResult[] deliveredOrders = [SELECT COUNT(Id) totalDelivered FROM Order__c WHERE OrderStatus__c = 'Delivered'];
        results.put('deliveredOrders', deliveredOrders[0].get('totalDelivered'));
        // Pending Orders (last month)
        AggregateResult[] pendingOrders = [SELECT COUNT(Id) totalPending FROM Order__c WHERE OrderStatus__c = 'Payment pending' AND OrderDate__c = LAST_MONTH];
        results.put('pendingOrders', pendingOrders[0].get('totalPending'));
        // Orders by Status (for pie chart)
        List<AggregateResult> ordersByStatus = [SELECT OrderStatus__c status, COUNT(Id) total FROM Order__c GROUP BY OrderStatus__c];
        results.put('ordersByStatus', ordersByStatus);
        List<String> statusLabels = new List<String>();
        List<Decimal> statusCounts = new List<Decimal>();

        for (AggregateResult ar : ordersByStatus) {
        statusLabels.add((String)ar.get('status'));
        statusCounts.add((Decimal)ar.get('total'));
        }
         results.put('statusLabels', statusLabels);
         results.put('statusCounts', statusCounts);
         

         List<AggregateResult> monthlyRevenue = [
    SELECT 
        CALENDAR_MONTH(OrderDate__c) month,
        CALENDAR_YEAR(OrderDate__c) year,
        SUM(OrderCost__c) revenue
    FROM Order__c
    WHERE 
        OrderStatus__c = 'Delivered' AND
        OrderDate__c >= :Date.newInstance(2025, 1, 1)
    GROUP BY 
        CALENDAR_YEAR(OrderDate__c),
        CALENDAR_MONTH(OrderDate__c)
    ORDER BY 
        CALENDAR_YEAR(OrderDate__c),
        CALENDAR_MONTH(OrderDate__c)
];

// Prepare lists to pass to the frontend
List<String> revenueMonthLabels = new List<String>();
List<Decimal> revenueValues = new List<Decimal>();

Map<Integer, String> monthMap = new Map<Integer, String>{
    1 => 'Jan', 2 => 'Feb', 3 => 'Mar', 4 => 'Apr',
    5 => 'May', 6 => 'Jun', 7 => 'Jul', 8 => 'Aug',
    9 => 'Sep', 10 => 'Oct', 11 => 'Nov', 12 => 'Dec'
};

for (AggregateResult ar : monthlyRevenue) {
    Integer month = (Integer) ar.get('month');
    Integer year = (Integer) ar.get('year');
    Decimal revenue = (Decimal) ar.get('revenue');
    
    revenueMonthLabels.add(monthMap.get(month) + ' ' + String.valueOf(year));
    revenueValues.add(revenue);
}

// Put in results map for frontend
    results.put('revenueMonthLabels', revenueMonthLabels);
    results.put('revenueValues', revenueValues);

    List<AggregateResult> topFiveItems = [SELECT itemName__c, SUM(itemQuantity__c) totalSold FROM OrderItem__c GROUP BY itemName__c LIMIT 5];

    List<String> topItemNames = new List<String>();
    List<Decimal> topItemQuantities = new List<Decimal>();

for (AggregateResult ar : topFiveItems) {
    topItemNames.add((String) ar.get('itemName__c'));
    topItemQuantities.add((Decimal) ar.get('totalSold'));
}

results.put('topFiveItemNames', topItemNames);
results.put('topFiveItemQuantities', topItemQuantities);
// Total number of orders till now
AggregateResult[] totalOrders = [SELECT COUNT(Id) total FROM Order__c];
   results.put('totalOrders', totalOrders[0].get('total'));

   // Total number of orders placed today
AggregateResult[] todaysOrders = [
    SELECT COUNT(Id) totalOrdersToday
    FROM Order__c
    WHERE OrderDate__c = TODAY
];

// Total revenue from today's orders (e.g., only Delivered)
AggregateResult[] todaysRevenue = [
    SELECT SUM(OrderCost__c) totalRevenueToday
    FROM Order__c
    WHERE OrderDate__c = TODAY AND OrderStatus__c = 'Delivered'
];
Decimal revenueToday = (Decimal) todaysRevenue[0].get('totalRevenueToday');
results.put('todaysRevenue', revenueToday != null ? revenueToday : 0.0);
// Add to results map
results.put('totalOrdersToday', todaysOrders[0].get('totalOrdersToday'));
List<AggregateResult> topUsersByEmail = [
    SELECT userEmail__c,COUNT(Id) totalOrders
    FROM Order__c
    WHERE userEmail__c != null
    GROUP BY userEmail__c 
    order by count(Id) desc
    LIMIT 5
];

// Prepare data if you want to return this
List<Map<String, Object>> topUserEmailData = new List<Map<String, Object>>();
for (AggregateResult ar : topUsersByEmail) {
    Map<String, Object> data = new Map<String, Object>();
    data.put('email', ar.get('userEmail__c'));
    data.put('totalOrders', ar.get('totalOrders'));
    topUserEmailData.add(data);
}

// Optionally store in result map
results.put('topUsersByEmail', topUserEmailData);

List<AggregateResult> recentTopSellingItemsAgg = [
    SELECT itemName__c, SUM(itemQuantity__c) totalSold
    FROM OrderItem__c
    WHERE itemCreated__c = LAST_N_DAYS:365
    GROUP BY itemName__c
    ORDER BY SUM(itemQuantity__c) DESC
    LIMIT 100
];

List<Map<String, Object>> recentTopSellingItems = new List<Map<String, Object>>();
for (AggregateResult ar : recentTopSellingItemsAgg) {
    if (ar.get('itemName__c') != null && ar.get('totalSold') != null) {
        Map<String, Object> itemData = new Map<String, Object>();
        itemData.put('itemName', String.valueOf(ar.get('itemName__c')));
        itemData.put('totalSold', ((Decimal) ar.get('totalSold')).intValue());
        recentTopSellingItems.add(itemData);
    }
}

results.put('recentTopSellingItems', recentTopSellingItems);


List<AggregateResult> revenueAgg = [
    SELECT itemName__c,
           SUM(itemQuantity__c) totalQuantity,
           AVG(itemPrice__c) avgPrice
    FROM OrderItem__c
    GROUP BY itemName__c
];
List<Map<String, Object>> revenueItems = new List<Map<String, Object>>();
for (AggregateResult ar : revenueAgg) {
    String itemName = String.valueOf(ar.get('itemName__c'));
    Decimal quantity = (Decimal) ar.get('totalQuantity');
    Decimal avgPrice = (Decimal) ar.get('avgPrice');
    Decimal revenue = quantity * avgPrice;

    Map<String, Object> itemData = new Map<String, Object>();
    itemData.put('itemName', itemName);
    itemData.put('totalRevenue', revenue);
    itemData.put('itemPrice', avgPrice);

    revenueItems.add(itemData);
}

results.put('topRevenueItems', revenueItems);  // You can name it just 'revenueItems' if preferred

Date today = Date.today();
Date firstDay = Date.newInstance(today.year(), today.month(), 1);
Date lastDay = firstDay.addMonths(1).addDays(-1); // Last day of the current month

List<AggregateResult> dailyRevenue = [
    SELECT 
        DAY_IN_MONTH(OrderDate__c) day,
        SUM(OrderCost__c) totalRevenue
    FROM Order__c
    WHERE 
        OrderStatus__c = 'Delivered' AND
        OrderDate__c >= :firstDay AND
        OrderDate__c <= :lastDay
    GROUP BY DAY_IN_MONTH(OrderDate__c)
    ORDER BY DAY_IN_MONTH(OrderDate__c)
];

// Prepare result lists
List<String> revenueDayLabels = new List<String>();
List<Decimal> revenuePerDay = new List<Decimal>();

for (AggregateResult ar : dailyRevenue) {
    Integer day = (Integer) ar.get('day');
    Decimal revenue = (Decimal) ar.get('totalRevenue');

    revenueDayLabels.add(String.valueOf(day)); // e.g., "1", "2", ..., "30"
    revenuePerDay.add(revenue != null ? revenue : 0);
}

// Pass to frontend (e.g., LWC/Chart.js)
results.put('revenueDayLabels', revenueDayLabels);
results.put('revenuePerDay', revenuePerDay);

List<AggregateResult> topUsersByEmail_v2 = [
    SELECT 
        userEmail__c,
        MIN(userName__c) userName,
        COUNT(Id) totalOrders
    FROM Order__c
    WHERE userEmail__c != null
    GROUP BY userEmail__c 
    ORDER BY COUNT(Id) DESC
    LIMIT 5
];

List<Map<String, Object>> topUserEmailData_v2 = new List<Map<String, Object>>();
for (AggregateResult ar : topUsersByEmail_v2) {
    Map<String, Object> data = new Map<String, Object>();
    data.put('email', ar.get('userEmail__c'));
    data.put('name', ar.get('userName'));
    data.put('totalOrders', ar.get('totalOrders'));
    topUserEmailData_v2.add(data);
}

results.put('topUsersByEmail_v2', topUserEmailData_v2);
List<AggregateResult> orderTypeAgg = [
    SELECT OrderType__c, COUNT(Id) total
    FROM Order__c
    WHERE OrderType__c != null
    GROUP BY OrderType__c
];
List<Map<String, Object>> orderTypes = new List<Map<String, Object>>();

for (AggregateResult ar : orderTypeAgg) {
    Map<String, Object> entry = new Map<String, Object>();
    entry.put('type', (String) ar.get('OrderType__c'));
    entry.put('count', (Integer) ar.get('total'));
    orderTypes.add(entry);
}

results.put('ordersByType', orderTypes);

    return results;
}

    public class OrderWrapper {
        @AuraEnabled public Integer id;
        @AuraEnabled public String orderNumber;
        @AuraEnabled public String orderDate;
        @AuraEnabled public String orderStatus;
        @AuraEnabled public String orderType;
        @AuraEnabled public String instructions;
        @AuraEnabled public List<OrderItem> orderItems;
        @AuraEnabled public String created_at;
        @AuraEnabled public OrderCost orderCost;
        @AuraEnabled public OrderAddresses orderAddresses;
        @AuraEnabled public OrderUserInformation orderUserInformation;
    }

    public class OrderItem {
        @AuraEnabled public Integer id;
        @AuraEnabled public Integer orderID;
        @AuraEnabled public Integer itemID;
        @AuraEnabled public Date itemDate;

        @AuraEnabled public String itemName;
        @AuraEnabled public Double quantity;
        @AuraEnabled public Double price;
        @AuraEnabled public List<Customization> customizations;

    }
    public class Customization {
    @AuraEnabled public String name;
    @AuraEnabled public String value;
   }
    public class OrderCost {
        @AuraEnabled public Double subTotal;
        @AuraEnabled public Double totalTax;
        @AuraEnabled public Double totalDiscount;
        @AuraEnabled public Double totalPackagingCharge;
        @AuraEnabled public Double totalDeliveryCharge;
        @AuraEnabled public Double totalAmount;
    }

    public class OrderAddresses {
        @AuraEnabled public String address;
        @AuraEnabled public String city;
        @AuraEnabled public String state;
        @AuraEnabled public String country;
        @AuraEnabled public String postalCode;
        @AuraEnabled public Double latitude;
        @AuraEnabled public Double longitude;
    }

    public class OrderUserInformation {
        @AuraEnabled public String mobileNumber;
        @AuraEnabled public String name;
        @AuraEnabled public String emailID;
    }

}
