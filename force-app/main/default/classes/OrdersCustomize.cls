public with sharing class OrdersCustomize {
   

    @AuraEnabled
    public static Map<String,Object> getDefaultData(){
        Map<String,Object> results = new Map<String,Object>();

        Date today = Date.today();
        Date firstDay = Date.newInstance(today.year(), today.month(), 1);
        Date lastDay = firstDay.addMonths(1).addDays(-1); 
        Integer daysInMonth = lastDay.day();

        List<AggregateResult> dailyRevenue = [
            SELECT DAY_IN_MONTH(OrderDate__c) day, SUM(OrderCost__c) totalRevenue
            FROM Order__c
            WHERE OrderStatus__c = 'Delivered' AND
                  OrderDate__c >= :firstDay AND OrderDate__c <= :lastDay
            GROUP BY DAY_IN_MONTH(OrderDate__c)
        ];

        // Map day to revenue
        Map<Integer, Decimal> dayToRevenue = new Map<Integer, Decimal>();
        for (AggregateResult ar : dailyRevenue) {
            Integer day = (Integer) ar.get('day');
            Decimal revenue = (Decimal) ar.get('totalRevenue');
            dayToRevenue.put(day, revenue != null ? revenue : 0);
        }

        // Fill complete list for all days
        List<String> revenueDayLabels = new List<String>();
        List<Decimal> revenuePerDay = new List<Decimal>();

        for (Integer i = 1; i <= daysInMonth; i++) {
            revenueDayLabels.add(String.valueOf(i));
            revenuePerDay.add(dayToRevenue.containsKey(i) ? dayToRevenue.get(i) : 0);
        }

        results.put('revenueDayLabels', revenueDayLabels);
        results.put('revenuePerDay', revenuePerDay);
        return results;
    }

   @AuraEnabled
public static Map<String, Object> getCustomizedData(Date fromDate, Date toDate) {
    Map<String, Object> results = new Map<String, Object>();

    // Validation check
    if (fromDate == null || toDate == null || fromDate > toDate) {
        results.put('revenueDayLabels', new List<String>());
        results.put('revenuePerDay', new List<Decimal>());
        return results;
    }

    // Query actual data per OrderDate__c
    List<AggregateResult> dailyRevenue = [
        SELECT OrderDate__c, SUM(OrderCost__c) totalRevenue
        FROM Order__c
        WHERE 
            OrderStatus__c = 'Delivered' AND
            OrderDate__c >= :fromDate AND
            OrderDate__c <= :toDate
        GROUP BY OrderDate__c
        ORDER BY OrderDate__c
    ];

    // Prepare output
    List<String> revenueDayLabels = new List<String>();
    List<Decimal> revenuePerDay = new List<Decimal>();

    for (AggregateResult ar : dailyRevenue) {
        Date orderDate = (Date) ar.get('OrderDate__c');
        Decimal revenue = (Decimal) ar.get('totalRevenue');

        // Convert date to DateTime for formatting
        DateTime dt = DateTime.newInstance(orderDate, Time.newInstance(0, 0, 0, 0));
        String formattedDate = dt.format('dd MMM');  // e.g., "26 Jun"

        revenueDayLabels.add(formattedDate);
        revenuePerDay.add(revenue != null ? revenue : 0);
    }

    results.put('revenueDayLabels', revenueDayLabels);
    results.put('revenuePerDay', revenuePerDay);

    
    
    return results;
}



}