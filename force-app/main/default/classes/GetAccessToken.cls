public with sharing class GetAccessToken {
    public static string getAccessToken() {
        Http http = new Http();
        HttpRequest request = new HttpRequest(); 
        request.setEndpoint('callout:Digirasa/auth/login/v2');
        request.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        request.setMethod('POST');
        String body = 'username=superadmin&password=Welcome@12';
        request.setBody(body);
        HttpResponse response = http.send(request);
        System.debug(response.getBody());
         Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
         String accessToken = (String) result.get('access_token');
        return accessToken;
    }
}