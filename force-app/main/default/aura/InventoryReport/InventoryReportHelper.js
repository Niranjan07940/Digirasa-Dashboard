({
    fetchData: function(component, startDate, endDate) {
        const action = component.get("c.getInventoryReport");

        action.setParams({
            startDate: startDate,
            endDate: endDate
        });

        action.setCallback(this, function(response) {
            const state = response.getState();
            if (state === "SUCCESS") {
                const allData = response.getReturnValue() || [];
                component.set("v.reportData", allData);
                component.set("v.currentPage", 1);
                component.set("v.isDataLoaded", allData.length > 0);
                this.paginateData(component);
            } else {
                console.error("Error fetching inventory report: ", response.getError());
                component.set("v.isDataLoaded", false);
            }
        });

        $A.enqueueAction(action);
    },

    paginateData: function(component) {
        const pageSize = component.get("v.pageSize");
        const currentPage = component.get("v.currentPage");
        const allData = component.get("v.reportData");

        const startIndex = (currentPage - 1) * pageSize;
        const endIndex = Math.min(startIndex + pageSize, allData.length);

        const paginated = allData.slice(startIndex, endIndex);
        component.set("v.paginatedData", paginated);
    },
    convertArrayOfObjectsToCSV: function(data) {
    if (!data || !data.length) return null;

    const columnDelimiter = ',';
    const lineDelimiter = '\n';
    const keys = [
        'inventoryID', 'inventoryName', 'uomName',
        'currentQuantity', 'totalQuantity', 'orderUsage',
        'warningThreshold', 'criticalThreshold', 'excessUsage',
        'hasTransactions', 'status'
    ];

    let csv = '';
    csv += keys.join(columnDelimiter);
    csv += lineDelimiter;

    data.forEach(item => {
        let row = keys.map(k => `"${item[k] != null ? item[k] : ''}"`);
        csv += row.join(columnDelimiter);
        csv += lineDelimiter;
    });

    return csv;
}

});
