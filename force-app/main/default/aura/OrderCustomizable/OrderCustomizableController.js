({
    doInit: function (component, event, helper) {
        var action = component.get("c.getDefaultData");
        action.setCallback(this, function (response) {
            if (response.getState() === "SUCCESS") {
                var data = response.getReturnValue();
                console.log(data);
                helper.renderChart(data);
            } else {
                console.error("Error in default data:", response.getError());
            }
        });
        $A.enqueueAction(action);
    },
    getRevenueData: function (component, event, helper) {
        var fromDate = component.get("v.fromDate");
        var toDate = component.get("v.toDate");

        if (!fromDate || !toDate) {
            alert("Please select both dates.");
            return;
        }

        var action = component.get("c.getCustomizedData");
        action.setParams({ fromDate: fromDate, toDate: toDate });
        action.setCallback(this, function (response) {
            if (response.getState() === "SUCCESS") {
                var data = response.getReturnValue();
                console.log(data);
                helper.renderChart(data);
            } else {
                console.error("Error in custom data:", response.getError());
            }
            
        });
        $A.enqueueAction(action);
    }
});
