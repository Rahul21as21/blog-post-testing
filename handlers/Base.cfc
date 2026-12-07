component extends="coldbox.system.EventHandler" {

    function preHandler( event, rc, prc, action, eventArguments  ){
        var adminEvents = ["admin", "post", "category"];
        var isAdmin = session.keyExists("user") && session.user == "admin";
        var currentEvent = rc.keyExists("event") ? rc.event : "";

        if (
            !isAdmin && 
            adminEvents.find(listFirst(currentEvent,"."))
        ) {
            relocate("main.home");
        } else if (isAdmin && adminEvents.find(listFirst(currentEvent,"."))) {
            event.setLayout("admin");
        } else if (isAdmin && currentEvent == "main.login") {
            relocate("admin.admin_home");
        }
	}
}
