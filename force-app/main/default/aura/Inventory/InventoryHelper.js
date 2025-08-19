({
    fetchData : function(component) {
        let action=component.get("c.getInventory");
        action.setCallback(this,function(response){
            var data = response.getReturnValue();
            console.log(data);
            
            component.set("v.data", data); 
            component.set("v.inventoryStats", data);
            this.renderChart(component, data);
            component.set("v.chartInitialized", true);
            let labels = data.inventoryMonthLabels;
            let values = data.inventoryValues;
            this.renderInventoryBarChart(labels, values);
            component.set("v.expiredItems", data.expiredItems);
            component.set("v.expiredCurrentPage", 1); // reset page
            this.paginateExpiredItems(component); 
            this.renderRecentItemsChart(component, data);
            component.set("v.LowStockCount", data.lowStockCount);
            component.set("v.NormalStock", data.normalStockCount);
            component.set("v.CriticalStock", data.criticalStockCount);
            component.set("v.OutStock", data.outOfStock);
            let items = data.allItems || [];
            component.set("v.allItems", items);
            this.setPaginatedItems(component, 1); // Set first page
        })
        $A.enqueueAction(action);

    },
    setPaginatedItems: function(component, pageNumber) {
    let pageSize = component.get("v.pageSize");
    let items = component.get("v.allItems");
    let totalPages = Math.ceil(items.length / pageSize);

    let start = (pageNumber - 1) * pageSize;
    let end = start + pageSize;

    let paginated = items.slice(start, end);

    component.set("v.currentPage", pageNumber);
    component.set("v.totalPages", totalPages);
    component.set("v.paginatedItems", paginated);
},
paginateExpiredItems: function (component) {
        let allItems = component.get("v.expiredItems") || [];
        let pageSize = component.get("v.expiredPageSize");
        let currentPage = component.get("v.expiredCurrentPage");

        let start = (currentPage - 1) * pageSize;
        let end = start + pageSize;

        let paginated = allItems.slice(start, end);
        component.set("v.paginatedExpiredItems", paginated);
    },
convertArrayOfObjectsToCSV: function(items) {
    if (!items || !items.length) {
        return null;
    }

    const columnDelimiter = ",";
    const lineDelimiter = "\n";
    const keys = [
        "inventoryId__c",
        "inventoryName__c",
        "quantity__c",
        "uomName__c",
        "price__c",
        "warningThreshold__c",
        "criticalThreshold__c",
        "expiryDate__c"
    ];

    let csv = keys.join(columnDelimiter);
    csv += lineDelimiter;

    items.forEach(item => {
        let row = keys.map(k => {
            let val = item[k] !== undefined ? item[k] : "";
            return `"${val}"`;
        }).join(columnDelimiter);
        csv += row + lineDelimiter;
    });

    return csv;
},

    exportExpiredItemsToCSV: function (component) {
    
    var expiredItems = component.get("v.expiredItems");
    

    if (!expiredItems || expiredItems.length === 0) {
        console.warn("No expired items found to export.");
        alert("No expired items to export.");
        return;
    }

    // Header
    var csv = 'Inventory Id,Name,Quantity,Expiry Date\n';

    expiredItems.forEach(function(item) {
        let row = [
            item.inventoryId__c || '',
            item.inventoryName__c || '',
            item.quantity__c || '',
            item.expiryDate__c || ''
        ];
        csv += row.map(field => `"${String(field).replace(/"/g, '""')}"`).join(',') + '\n';
    });

    // Convert to data URI and open it
    let csvEncoded = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csv);
    window.open(csvEncoded);
},
    renderChart: function(component, data) {
        var total = data.totalItems;
        var low = data.lowStockCount;
        var critical = data.criticalStockCount;
        var out = data.outOfStock;
        var normal = total - low - critical - out;

        var ctx = document.getElementById("stockHealthChart").getContext("2d");
        new Chart(ctx, {
            type: 'bar',
            data: {
                labels: ["Inventory"],
                datasets: [
                    {
                        label: "Normal Stock",
                        data: [normal],
                        backgroundColor: "green"
                    },
                    {
                        label: "Low Stock",
                        data: [low],
                        backgroundColor: "yellow"
                    },
                    {
                        label: "Critical Stock",
                        data: [critical],
                        backgroundColor: "orange"
                    },
                    {
                        label: "Out of Stock",
                        data: [out],
                        backgroundColor: "red"
                    }
                ]
            },
            options: {
                responsive: true,
                scales: {
                    y: {
                        beginAtZero: true,
                        title: { display: true, text: "Item Count" }
                    },
                    x: {
                        title: { display: true, text: "Stock Level" }
                    }
                }
            }
        });
    },

    getStockExist: function(component){
        let action=component.get("c.getStockExists");
        action.setCallback(this,function(response){
            var data = response.getReturnValue();
            component.set("v.lowStock", data.lowStock);
            component.set("v.outOfStock", data.outOfStock);
            
        })
        $A.enqueueAction(action);

    },
renderInventoryBarChart: function(labels, values) {
    const ctx = document.getElementById('inventoryBarChart').getContext('2d');

    // Destroy previous chart if exists
    if (window.inventoryChartInstance) {
        window.inventoryChartInstance.destroy();
    }

    window.inventoryChartInstance = new Chart(ctx, {
        type: 'bar',
        data: {
            labels: labels, // ['Jan 2025', 'Feb 2025', ...]
            datasets: [{
                label: 'Inventory Value',
                data: values, // [1200, 800, 950, ...]
                backgroundColor: 'rgba(54, 162, 235, 0.7)',
                borderColor: 'rgba(54, 162, 235, 1)',
                borderWidth: 1
            }]
        },
        options: {
            responsive: true,
            maintainAspectRatio: false,
            scales: {
                yAxes: [{
                    ticks: {
                        beginAtZero: true,
                        callback: function(value) {
                            return '₹' + value;
                        }
                    },
                    scaleLabel: {
                        display: true,
                        labelString: 'Value (₹)'
                    }
                }],
                xAxes: [{
                    scaleLabel: {
                        display: true,
                        labelString: 'Month'
                    }
                }]
            },
            plugins: {
                legend: {
                    display: true
                }
            }
        }
    });
},
renderRecentItemsChart: function(component, data) {
    const ctx = document.getElementById("recentItemsChart").getContext("2d");

    const recentItems = data.recentInventoryItems || [];

    const labels = recentItems.map(i => i.inventoryName__c || 'Unnamed');
    const values = recentItems.map(i => i.price__c || 0);

    if (window.recentItemsChart) {
        window.recentItemsChart.destroy();
    }

    window.recentItemsChart = new Chart(ctx, {
        type: 'bar',
        data: {
            labels: labels,
            datasets: [{
                label: 'Price (₹)',
                data: values,
                backgroundColor: '#3498db'
            }]
        },
        options: {
            indexAxis: 'y',
            responsive: true,
            plugins: {
                legend: { display: false },
                tooltip: {
                    callbacks: {
                        label: function(context) {
                            return `${context.label}: ₹${context.raw}`;
                        }
                    }
                }
            },
            scales: {
                x: {
                    beginAtZero: true,
                    title: {
                        display: true,
                        text: 'Total Worth'
                    }
                },
                y: {
                    title: {
                        display: true,
                        text: 'Item Name'
                    }
                }
            }
        }
    });
}




})