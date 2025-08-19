({
    getMenusAndItems : function(component) {
       
        let action=component.get('c.getMenus');
        action.setCallback(this,function(response){
            let data = response.getReturnValue();
            console.log(data);
            let totalMenus = data.length;
            let activeMenus = 0;
            let inactiveMenus = 0;
            let menusWithActiveCategories = 0;
            let menusWithInactiveCategories = 0;
            let totalCategories = 0; // <-- NEW

            data.forEach(menu => {
                if (menu.status) {
                    activeMenus++;
                } else {
                    inactiveMenus++;
                }

                let hasActiveCategory = false;
                let hasInactiveCategory = false;

                if (menu.category && menu.category.length > 0) {
                    totalCategories += menu.category.length; // <-- COUNTING CATEGORIES

                    menu.category.forEach(cat => {
                        if (cat.status) {
                            hasActiveCategory = true;
                        } else {
                            hasInactiveCategory = true;
                        }
                    });
                }

                if (hasActiveCategory) menusWithActiveCategories++;
                if (hasInactiveCategory) menusWithInactiveCategories++;
            });

            component.set("v.totalMenus", totalMenus);
            component.set("v.activeMenus", activeMenus);
            component.set("v.inactiveMenus", inactiveMenus);
            component.set("v.menusWithActiveCategories", menusWithActiveCategories);
            component.set("v.menusWithInactiveCategories", menusWithInactiveCategories);
            component.set("v.totalCategories", totalCategories);
        });
        $A.enqueueAction(action);
    },

    getItem:function(component){
        console.log('items menu');
        let action=component.get('c.menuItems');
        action.setCallback(this,function(response){
            let data = response.getReturnValue();
            console.log(data);
            let totalItems = data.length;
            let tagCounts = {};

            data.forEach(item => {
            if (item.tags && item.tags.length > 0) {
            item.tags.forEach(tag => {
                let tagName = tag.tagName.trim();
                if (!tagCounts[tagName]) {
                tagCounts[tagName] = 0;
                }
                tagCounts[tagName]++;
            });
            } else {
        // Count items with no tags
            if (!tagCounts['No Tag']) {
                tagCounts['No Tag'] = 0;
            }
            tagCounts['No Tag']++;
            }
        });
        component.set('v.totalItems',totalItems);
        console.log('Total Items:', totalItems);
        console.log('Tag Breakdown:', JSON.stringify(tagCounts, null, 2));
        let tagList = [];
        for (let tagName in tagCounts) {
         tagList.push({ tag: tagName, count: tagCounts[tagName] });
        } 
        component.set('v.tagList', tagList);
        }) 
        $A.enqueueAction(action);
    }
})