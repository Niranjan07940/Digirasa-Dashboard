({
    renderChart: function (data) {
        setTimeout(function () {
            const canvas = document.getElementById('customRevenueChart');
            if (!canvas) {
                console.error("Canvas not found");
                return;
            }

            const ctx = canvas.getContext('2d');
            const labels = data.revenueDayLabels || [];
            const values = data.revenuePerDay || [];

            if (window.customRevenueChart) {
                window.customRevenueChart.destroy();
            }

            window.customRevenueChart = new Chart(ctx, {
                type: 'line',
                data: {
                    labels: labels,
                    datasets: [{
                        label: 'Revenue (₹)',
                        data: values,
                        fill: true,
                        borderColor: '#0070d2',
                        backgroundColor: 'rgba(0,112,210,0.1)',
                        tension: 0.3
                    }]
                },
                options: {
    responsive: true,
    maintainAspectRatio: false,
    scales: {
        x: {
            type: 'category', // 👈 force category spacing (important!)
            title: { display: true, text: 'Day of Month' },
            ticks: {
                autoSkip: false // 👈 ensures even 4–6 days show full width
            }
        },
        y: {
            beginAtZero: true,
            title: { display: true, text: 'Revenue (₹)' }
        }
    },
    plugins: {
        legend: { display: true, position: 'bottom' },
        tooltip: {
            callbacks: {
                label: function (context) {
                    return `₹ ${context.raw}`;
                }
            }
        }
    }
}

            });
        }, 0);
    }
});



// options: {
//                     responsive: true,
//                     scales: {
//                         x: {
//                             title: { display: true, text: 'Day of Month' }
//                         },
//                         y: {
//                             beginAtZero: true,
//                             title: { display: true, text: 'Revenue (₹)' }
//                         }
//                     },
//                     plugins: {
//                         legend: { display: true, position: 'bottom' },
//                         tooltip: {
//                             callbacks: {
//                                 label: function (context) {
//                                     return `₹ ${context.raw}`;
//                                 }
//                             }
//                         }
//                     }
//                 }