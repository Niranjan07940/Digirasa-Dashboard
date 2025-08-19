
    ({
    doLogin : function(component, event, helper) {
        // Clear previous errors
        component.set("v.errorMessage", "");
        component.set("v.isLoading", true); // Set loading to true

        // Call the secure 'login' method from our new ApiService
        var action = component.get("c.login"); 
        action.setParams({
            username: component.get("v.username"),
            password: component.get("v.password")
        });
        
        action.setCallback(this, function(response) {
            component.set("v.isLoading", false); // Set loading to false on completion
            var state = response.getState();
            if (state === "SUCCESS") {
                console.log(response.getReturnValue());
                // SUCCESS! The tokens are now stored securely on the server.
                // We do NOT get them back here.
                
                // Fire the event to tell the parent component we are logged in.
                // var loginSuccessEvent = component.getEvent("onloginsuccess");
                // loginSuccessEvent.fire();
                
            } else {
                // Handle login failure
                var errors = response.getError();
                var message = "Unknown error";
                if (errors && Array.isArray(errors) && errors.length > 0) {
                    message = errors[0].message;
                }
                component.set("v.errorMessage", "Login failed: " + message);
            }
        });
        
        $A.enqueueAction(action);
    }
})
