public with sharing class InventoryReport {
    @AuraEnabled
    public static List<ReportItem> getInventoryReport(String startDate, String endDate) {
            String token=GetAccessToken.getAccessToken();
            Http http = new Http();
            HttpRequest request = new HttpRequest();
            request.setEndpoint('callout:Digirasa/inventory/consumptionReport?start_date=' + startDate + '&end_date=' + endDate);
            request.setHeader('Content-Type', 'application/json');
            request.setHeader('Authorization', 'Bearer ' + token);
            request.setMethod('GET');
            HttpResponse response = http.send(request);

            ReportDetails res = (ReportDetails) JSON.deserialize(response.getBody(), ReportDetails.class);
            return res.summary; 
    }

    public class ReportDetails {
        @AuraEnabled
        public List<ReportItem> summary;
    }
    public class ReportItem {
        @AuraEnabled public Integer inventoryID;
        @AuraEnabled public String inventoryName;
        @AuraEnabled public String uomName;
        @AuraEnabled public Decimal totalQuantity;
        @AuraEnabled public Decimal orderUsage;
        @AuraEnabled public Decimal excessUsage;
        @AuraEnabled public Boolean hasTransactions;
        @AuraEnabled public Decimal currentQuantity;
        @AuraEnabled public Decimal warningThreshold;
        @AuraEnabled public Decimal criticalThreshold;
        @AuraEnabled public String status;
    }
}
