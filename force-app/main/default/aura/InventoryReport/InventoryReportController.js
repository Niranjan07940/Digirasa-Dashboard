({
    handleGetReport: function(component, event, helper) {
        const startDate = component.get("v.startDate");
        const endDate = component.get("v.endDate");

        if (!startDate || !endDate) {
            alert("Please select both Start Date and End Date.");
            return;
        }

        helper.fetchData(component, startDate, endDate);
    },

    nextPage: function(component, event, helper) {
        let currentPage = component.get("v.currentPage");
        const totalPages = Math.ceil(component.get("v.reportData").length / component.get("v.pageSize"));

        if (currentPage < totalPages) {
            component.set("v.currentPage", currentPage + 1);
            helper.paginateData(component);
        }
    },

    previousPage: function(component, event, helper) {
        let currentPage = component.get("v.currentPage");
        if (currentPage > 1) {
            component.set("v.currentPage", currentPage - 1);
            helper.paginateData(component);
        }
    },
    exportToCSV: function(component, event, helper) {
    const data = component.get("v.reportData");
    if (!data || data.length === 0) {
        alert("No data to export.");
        return;
    }

    const csv = helper.convertArrayOfObjectsToCSV(data);
    if (!csv) return;

    const hiddenElement = document.createElement('a');
    hiddenElement.href = 'data:text/csv;charset=utf-8,' + encodeURI(csv);
    hiddenElement.target = '_self';
    hiddenElement.download = 'Inventory_Report.csv';
    document.body.appendChild(hiddenElement);
    hiddenElement.click();
    document.body.removeChild(hiddenElement);
}

});
