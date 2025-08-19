({
    doInit : function(component, event, helper) {
        console.log('order');
        let action=component.get('c.getOrders');
        action.setCallback(this, function(response){
            let state=response.getState();
            let data=response.getReturnValue();
            console.log(state)
            console.log(data);
        
            helper.renderPieChart(data); 
            helper.renderRevenueChart(data); 
            component.set("v.chartData", data);
            helper.renderCharts(component, data);
            component.set("v.labels", data.topFiveItemNames);
            component.set("v.quantities", data.topFiveItemQuantities);
            component.set("v.topRevenueItems", data.topRevenueItems);
            
            helper.drawChart(component);
            component.set('v.totalItemsSoldtoday',data.totalOrdersToday);
            component.set('v.todayRevenue',data.todaysRevenue);
            component.set("v.userData", data);
            
            helper.renderRecentTopSellingItemsChart(component,data);
            

            component.set("v.topUsers", data.topUsersByEmail_v2);
            component.set("v.ordersByType", data.ordersByType);

           
            component.set('v.totalRevenue',data.totalRevenue)
            component.set('v.totalOrders',data.totalOrders);
        })

        $A.enqueueAction(action);
    },
    exportTopUsersToCSV: function(component, event, helper) {
    helper.exportTopUsersToCSV(component);
},
exportOrdersByTypeToCSV: function(component, event, helper) {
    helper.exportOrdersByTypeHelper(component);
}



    

})