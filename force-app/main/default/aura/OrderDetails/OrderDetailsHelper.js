({
    updatePage: function (component) {
    let allOrders = component.get("v.orderDetails");
    let page = component.get("v.currentPage");
    let size = component.get("v.pageSize");
    let totalPages = Math.ceil(allOrders.length / size);

    component.set("v.totalPages", totalPages);

    let start = (page - 1) * size;
    let end = start + size;

    let pageData = allOrders.slice(start, end);
    component.set("v.currentPageOrders", pageData);
}

})