public with sharing class MenuData {
    @AuraEnabled
    public static List<Menu> getMenus() {
        String token = 'eyJhbGciOiJFUzUxMiIsInR5cCI6IkpXVCJ9.eyJ1c2VySUQiOjEsImV4cCI6MTc0OTQwMjQ2MH0.AIuywLJuUmKpE2Adj-xPvVRyvQzI1LDUzHAnx0la-mgHeKSCCq5egwxX5PybX9HXRVq-N4M5P35MRN2ex4Q8muz5AU3IzBGEI_YAsv3n0MDSA5A3QUdutbsPcqTWwtmIfBjAvLq3hw2WXlkH5pVMA1HLK3IwwMY2FNGkcePhfwBTkT5o';
        Http http = new Http();
        HttpRequest request = new HttpRequest(); 
        request.setEndpoint('callout:Digirasa/menu/menuWithItems');
        request.setHeader('Content-Type','application/json');
        request.setHeader('Authorization', 'bearer ' + token);
        request.setMethod('GET');
        HttpResponse response = http.send(request);
        System.debug(response.getStatusCode());
        System.debug(response.getBody());
        MenuResponse parsedResponse = (MenuResponse) JSON.deserialize(response.getBody(), MenuResponse.class);
        return parsedResponse.data;
    }
    public class MenuResponse {
    public String message;
    @AuraEnabled
    public List<Menu> data;
}

public class Menu {
    @AuraEnabled
    public String name;
    @AuraEnabled
    public Integer level;
    @AuraEnabled
    public Boolean status;
    @AuraEnabled
    public String updated_at;
    @AuraEnabled
    public Integer updated_by;
    public String description;
    @AuraEnabled
    public Integer id;
    public Integer prevLevelID;
    public String created_at;
    public Integer created_by;
    @AuraEnabled
    public List<Category> category;
}

public class Category {
    @AuraEnabled
    public String name;
    public Integer level;
    @AuraEnabled
    public Boolean status;
    public String updated_at;
    public Integer updated_by;
    public String description;
    @AuraEnabled
    public Integer id;
    public Integer prevLevelID;
    public String created_at;
    public Integer created_by;
    @AuraEnabled
    public List<MenuItem> menuItems;
}

public class MenuItem {
    @AuraEnabled
    public Integer id;
    @AuraEnabled
    public Integer itemID;
    @AuraEnabled
    public Boolean status;
    @AuraEnabled
    public String updated_at;
    @AuraEnabled
    public Integer updated_by;
    @AuraEnabled
    public Integer menuID;
    @AuraEnabled
    public Double price;
    public String created_at;
    public Integer created_by;
    @AuraEnabled
    public String name;
    public String description;
    public String recipe;
}


    
@AuraEnabled
public static List<MenuItems> menuItems() {
    String token = 'eyJhbGciOiJFUzUxMiIsInR5cCI6IkpXVCJ9.eyJ1c2VySUQiOjEsImV4cCI6MTc0OTQwMjQ2MH0.AIuywLJuUmKpE2Adj-xPvVRyvQzI1LDUzHAnx0la-mgHeKSCCq5egwxX5PybX9HXRVq-N4M5P35MRN2ex4Q8muz5AU3IzBGEI_YAsv3n0MDSA5A3QUdutbsPcqTWwtmIfBjAvLq3hw2WXlkH5pVMA1HLK3IwwMY2FNGkcePhfwBTkT5o';
    Http http = new Http();
    HttpRequest request = new HttpRequest();
    request.setEndpoint('callout:Digirasa/menu/getItem');
    request.setHeader('Content-Type','application/json');
    request.setHeader('Authorization', 'Bearer ' + token);
    request.setMethod('GET');
    
    HttpResponse response = http.send(request);
    System.debug(response.getStatusCode());
    System.debug(response.getBody());
    MenuResponseItem itemRes = (MenuResponseItem) JSON.deserialize(response.getBody(), MenuResponseItem.class);
    return itemRes.data;
    
}

    
    public class MenuResponseItem {
    public String message;
    @AuraEnabled
    public List<MenuItems> data;
    }

public class MenuItems {
    @AuraEnabled
    public Integer id;
    @AuraEnabled
    public String name;
    public String description;
    public Decimal price;
    public String recipe;
    @AuraEnabled
    public List<BOM> bom;
    @AuraEnabled
    public List<Tag> tags;
}

public class BOM {
    @AuraEnabled
    public Integer id;
    public Inventory inventory;
    public UOM uom;
    public Decimal quantity;
}

public class Inventory {
    public Integer id;
    public String name;
}

public class UOM {
    public Integer id;
    public String name;
}

public class Tag {
    @AuraEnabled
    public String tagName;
    @AuraEnabled
    public Integer tagID;
}



    
}