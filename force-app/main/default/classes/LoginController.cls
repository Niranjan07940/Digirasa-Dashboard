public with sharing class LoginController {
    @AuraEnabled
    public static String login(String username, String password) {
        RefreshTokensLoading.deleteTokens();
        Http http = new Http();
        HttpRequest request= new HttpRequest();
        request.setEndpoint('callout:Digirasa/auth/login/v2');
        request.setHeader('Content-Type', 'application/x-www-form-urlencoded');
        request.setMethod('POST');
        String body = 'username='+username+'&password='+password;
        request.setBody(body);
        HttpResponse response = http.send(request);
        System.debug(response.getBody());
        Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
        String accessToken = (String) result.get('access_token');
        String refreshToken = (String) result.get('refresh_token');
        Token__c t= new Token__c();
        t.AccessToken__c=accessToken;
        t.RefreshToken__c=refreshToken;
        insert t;
        return accessToken+refreshToken;
    }
}