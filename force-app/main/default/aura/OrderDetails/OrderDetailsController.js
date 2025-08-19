({
    doInit: function (component, event, helper) {
    const today = $A.localizationService.formatDate(new Date(), "YYYY-MM-DD");
    component.set("v.fromDate", today);
    component.set("v.toDate", today);

    let action = component.get("c.getFilteredOrders");
    action.setParams({
        fromDate: today,
        toDate: today
    });

    action.setCallback(this, function (response) {
        if (response.getState() === "SUCCESS") {
            let orders = response.getReturnValue();
            component.set("v.orderDetails", orders); // Store all
            component.set("v.currentPage", 1);
            helper.updatePage(component); // Display first 10
        } else {
            console.error("Error fetching today's orders");
        }
    });

    $A.enqueueAction(action);
},

    getOrders: function(component, event, helper) {
    let action = component.get("c.getFilteredOrders");
    action.setParams({
        fromDate: component.get("v.fromDate"),
        toDate: component.get("v.toDate")
    });

    action.setCallback(this, function(response) {
        if (response.getState() === "SUCCESS") {
            let orders = response.getReturnValue();
            component.set("v.orderDetails", orders);
            component.set("v.currentPage", 1);
            helper.updatePage(component);
        }
    });

    $A.enqueueAction(action);
},

    nextPage: function(component, event, helper) {
        let currentPage = component.get("v.currentPage");
        component.set("v.currentPage", currentPage + 1);
        helper.updatePage(component);
    },

    previousPage: function(component, event, helper) {
        let currentPage = component.get("v.currentPage");
        component.set("v.currentPage", currentPage - 1);
        helper.updatePage(component);
    },
    exportToCSV: function (component, event, helper) {
    let orders = component.get("v.currentPageOrders");
    
    if (!orders || !orders.length) {
        alert("No data to export.");
        return;
    }

    // Build CSV Header
    let csv = 'Order Number,Order Date,Status,Type,User Name,Email,Phone\n';

    // Build Rows
    orders.forEach(order => {
        let row = [
            order.OrderNumber__c || '',
            order.OrderDate__c || '',
            order.OrderStatus__c || '',
            order.OrderType__c || '',
            order.userName__c || '',
            order.userEmail__c || '',
            order.userNumber__c || ''
        ];
        csv += row.map(field => `"${(field + '').replace(/"/g, '""')}"`).join(',') + '\n';
    });
    console.log("exporting")

    // Create and click a hidden link
    let hiddenElement = document.createElement('a');
    hiddenElement.href = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csv);
    hiddenElement.target = '_self';
    hiddenElement.download = 'Orders.csv';
    document.body.appendChild(hiddenElement); // Required for Firefox
    hiddenElement.click();
    document.body.removeChild(hiddenElement);
}

})