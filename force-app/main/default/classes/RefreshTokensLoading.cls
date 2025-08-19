public with sharing class RefreshTokensLoading {
    @AuraEnabled
    public static void deleteTokens(){
        Token__c t =[select id from Token__c];
        delete t;

    }
}