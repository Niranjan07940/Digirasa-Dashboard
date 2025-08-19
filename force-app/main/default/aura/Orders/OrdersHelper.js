({
    
    renderPieChart: function(data) {
    const ctx = document.getElementById("statusChart").getContext("2d");
    new Chart(ctx, {
        type: 'pie',
        data: {
            labels: data.statusLabels,
            datasets: [{
                label: 'Orders by Status',
                data: data.statusCounts,
                backgroundColor: [
                    'rgba(75, 192, 192, 0.6)',
                    'rgba(255, 99, 132, 0.6)',
                    'rgba(255, 206, 86, 0.6)',
                    'rgba(153, 102, 255, 0.6)'
                ],
                borderWidth: 1
                
            }]
        },
        options: {
            responsive: true,
            title: {
                display: true,
                text: 'Orders Distribution by Status'
            }
        }
    });

},

renderRevenueChart:function(data){
    new Chart(document.getElementById("revenueSummaryChart"), {
    type: 'bar',
    data: {
        labels: ["Total Revenue", "Last Month", "Last Week"],
        datasets: [{
            label: "Revenue (₹)",
            data: [data.totalRevenue, data.monthlyRevenue, data.weeklyRevenue],
            backgroundColor: [
                "rgba(75, 192, 192, 0.6)",
                "rgba(255, 206, 86, 0.6)",
                "rgba(153, 102, 255, 0.6)"
            ]
        }]
    },
    options: {
        responsive: true,
        title: {
            display: true,
            text: "Revenue Summary"
        },
        scales: {
            yAxes: [{
                ticks: {
                    beginAtZero: true
                }
            }]
        }
    }
});

},
renderCharts: function(component, data) {
        // Monthly Revenue Bar Chart
        new Chart(document.getElementById("monthlyChart"), {
            type: 'bar',
            data: {
                labels: data.revenueMonthLabels,
                datasets: [{
                    label: "Monthly Revenue (₹)",
                    data: data.revenueValues,
                    backgroundColor: "rgba(54, 162, 235, 0.6)"
                }]
            },
            options: {
                responsive: true,
                title: { display: true, text: "Monthly Revenue Since April" }
            }
        });
    },
    drawChart: function(component) {
    const labels = component.get("v.labels");
    const data = component.get("v.quantities");
    const revenueItems = component.get("v.topRevenueItems"); // Make sure this attribute is set in your component

    const canvas = component.find("topItemsChart").getElement();
    const ctx = canvas.getContext("2d");

    new Chart(ctx, {
        type: 'pie',
        data: {
            labels: labels,
            datasets: [{
                label: 'Top 5 Sold Items',
                data: data,
                backgroundColor: [
                    '#FF6384', '#36A2EB', '#FFCE56', '#4BC0C0', '#9966FF'
                ],
                borderWidth: 1
            }]
        },
        options: {
            responsive: true,
            plugins: {
                legend: {
                    position: 'bottom'
                },
                title: {
                    display: true,
                    text: 'Top 5 Sold Items'
                },
                tooltip: {
                    callbacks: {
                        label: function(context) {
                            const index = context.dataIndex;
                            const item = revenueItems[index];

                            const quantity = context.raw;
                            const name = context.label;
                            const price = item.itemPrice;
                            const revenue = item.totalRevenue;

                            return [
                                `Item: ${name}`,
                                `Sold: ${quantity}`,
                                `Price: ₹${parseFloat(price).toFixed(2)}`,
                                `Revenue: ₹${parseFloat(revenue).toFixed(2)}`
                            ];
                        }
                    }
                }
            }
        }
    });
},
exportTopUsersToCSV: function(component) {
    const topUsers = component.get("v.topUsers");

    if (!topUsers || topUsers.length === 0) {
        alert("No top users to export.");
        return;
    }

    // CSV Header
    let csv = 'S.No,User Name,Email,Total Orders\n';

    // CSV Rows
    topUsers.forEach((user, index) => {
        let row = [
            index + 1,
            user.name || '',
            user.email || '',
            user.totalOrders || 0
        ];
        csv += row.map(field => `"${String(field).replace(/"/g, '""')}"`).join(',') + '\n';
    });

    // Download CSV
    const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' });
    const link = document.createElement("a");
    const url = URL.createObjectURL(blob);

    link.setAttribute("href", url);
    link.setAttribute("download", "TopUsersByOrders.csv");
    link.style.visibility = 'hidden';
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
},
exportTopUsersToCSV: function(component) {
    const topUsers = component.get("v.topUsers");

    if (!topUsers || topUsers.length === 0) {
        alert("No top users to export.");
        return;
    }

    let csv = 'S.No,User Name,Email,Total Orders\n';

    topUsers.forEach((user, index) => {
        let row = [
            index + 1,
            user.name || '',
            user.email || '',
            user.totalOrders || 0
        ];
        csv += row.map(field => `"${String(field).replace(/"/g, '""')}"`).join(',') + '\n';
    });

    // This block ensures compatibility in Lightning environment
    const hiddenElement = document.createElement('a');
    hiddenElement.href = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csv);
    hiddenElement.target = '_self';
    hiddenElement.download = 'TopUsersByOrders.csv';
    document.body.appendChild(hiddenElement); // Required for Firefox
    hiddenElement.click();
    document.body.removeChild(hiddenElement);
},
exportOrdersByTypeHelper: function(component) {
    const orders = component.get("v.ordersByType");

    if (!orders || orders.length === 0) {
        alert("No orders to export.");
        return;
    }

    let csv = 'Order Type,Order Count\n';

    orders.forEach(order => {
        const row = [
            order.type || '',
            order.count || 0
        ];
        csv += row.map(field => `"${String(field).replace(/"/g, '""')}"`).join(',') + '\n';
    });

    const hiddenElement = document.createElement('a');
    hiddenElement.href = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csv);
    hiddenElement.target = '_self';
    hiddenElement.download = 'OrdersByType.csv';
    document.body.appendChild(hiddenElement); // For Firefox compatibility
    hiddenElement.click();
    document.body.removeChild(hiddenElement);
},



    
renderRecentTopSellingItemsChart: function(component, data) {
    const ctx = document.getElementById("recentTopItemsChart").getContext("2d");
    const items = data.recentTopSellingItems || [];

    if (!items.length) {
        ctx.font = "16px Arial";
        ctx.fillText("No recent top-selling items in the last 3 days.", 10, 50);
        return;
    }

    const labels = items.map(i => i.itemName);
    const values = items.map(i => i.totalSold);

    const backgroundColors = labels.map(() => 
        `hsl(${Math.floor(Math.random() * 360)}, 60%, 60%)`
    );

    if (window.recentTopItemsChart) {
        window.recentTopItemsChart.destroy();
    }

    window.recentTopItemsChart = new Chart(ctx, {
        type: 'bar',
        data: {
            labels: labels,
            datasets: [{
                label: 'Units Sold (Last 3 Days)',
                data: values,
                backgroundColor: backgroundColors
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
                            return `${context.label}: ${context.raw} units`;
                        }
                    }
                }
            },
            scales: {
                x: {
                    title: { display: true, text: 'Quantity Sold' }
                },
                y: {
                    title: { display: true, text: 'Item Name' }
                }
            }
        }
    });
},


})