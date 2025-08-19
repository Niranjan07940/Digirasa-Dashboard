({
    doInit : function(component, event, helper) {
        console.log('initialized');
        helper.getMenusAndItems(component);
        helper.getItem(component);
        

    }
})