({
    
    doInit: function(component,event,helper){
        helper.getStockExist(component);
        if (!component.get("v.chartInitialized")) {
            helper.fetchData(component);
        }  
   
    },
    nextPage: function(component, event, helper) {
    let currentPage = component.get("v.currentPage");
    let totalPages = component.get("v.totalPages");
    if (currentPage < totalPages) {
        helper.setPaginatedItems(component, currentPage + 1);
    }
},

previousPage: function(component, event, helper) {
    let currentPage = component.get("v.currentPage");
    if (currentPage > 1) {
        helper.setPaginatedItems(component, currentPage - 1);
    }
},
exportToCSV: function(component, event, helper) {
    // const data = component.get("v.allItems") || {};
    const items = component.get("v.allItems")

    if (!items.length) {
        alert("No data to export.");
        return;
    }

    let csv = helper.convertArrayOfObjectsToCSV(items);
    if (csv === null) return;

    let hiddenElement = document.createElement("a");
    hiddenElement.href = "data:text/csv;charset=utf-8," + encodeURI(csv);
    hiddenElement.target = "_self";
    hiddenElement.download = "InventoryItems.csv";
    document.body.appendChild(hiddenElement);
    hiddenElement.click();
    document.body.removeChild(hiddenElement);
    
},
previousExpiredPage: function (component, event, helper) {
        let page = component.get("v.expiredCurrentPage");
        if (page > 1) {
            component.set("v.expiredCurrentPage", page - 1);
            helper.paginateExpiredItems(component);
        }
    },

    nextExpiredPage: function (component, event, helper) {
        let page = component.get("v.expiredCurrentPage");
        let items = component.get("v.expiredItems");
        let pageSize = component.get("v.expiredPageSize");
        let maxPage = Math.ceil(items.length / pageSize);
        if (page < maxPage) {
            component.set("v.expiredCurrentPage", page + 1);
            helper.paginateExpiredItems(component);
        }
    },
    exportExpiredToCSV: function (component, event, helper) {
    helper.exportExpiredItemsToCSV(component);
    console.log("calling controller");
}






})