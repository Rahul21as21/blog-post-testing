component extends="Base" {
    property name="CategoryService" inject="CategoryService";
	property name="PostService" inject="PostService";
	property name="UserService" inject="UserService";


    function addedit_category( event, rc, prc ){
		if(rc.keyExists("edit")){
			var edit_content = CategoryService.listcategory(rc.id);
			prc.edit_content = edit_content;
		}

		if(structKeyExists(rc, "submit")){
			var id = rc.keyExists("edit") && len(rc.id)? rc.id : 0;
			CategoryService.categorysave(rc.category_title, rc.category_description, id);
			session.flashMessage = (id != 0)
				? { "type": "success", "title": "Updated", "text": "Category updated successfully." }
				: { "type": "success", "title": "Added", "text": "Category added successfully." };
			relocate( "category.category_list" );
		}

		var categoryList = CategoryService.listcategory();
		prc.categoryList = categoryList;
	
		event.setView( "category/addedit_category" );
	}


	function category_list( event, rc, prc ){

		if(rc.keyExists("delete")){
            var list = CategoryService.groupingcategory(rc.id);
            if(list.recordCount){
                session.flashMessage = { "type": "warning", "title": "Cannot Delete Category", "text": "Selected item cannot be deleted because it is already mapped in a post." };
            }
            else{
                CategoryService.deletecategory(rc.id);
                session.flashMessage = { "type": "success", "title": "Deleted", "text": "Data deleted successfully." };
            }
		}
		var categoryList = CategoryService.listcategory();
        // writeDump(categoryList);abort;
		prc.categoryList = categoryList;
		event.setView( "category/category_list" );
	}

    	function data( event, rc, prc ){
		return [
			{ "id" : createUUID(), "name" : "Luis" },
			{ "id" : createUUID(), "name" : "Joe" },
			{ "id" : createUUID(), "name" : "Bob" },
			{ "id" : createUUID(), "name" : "Darth" }
		];
	}

	/**
	 * Relocation example
	 */
	function doSomething( event, rc, prc ){
		relocate( "main.index" );
	}

	/**
	 * --------------------------------------------------------------------------
	 * Implicit Actions
	 * --------------------------------------------------------------------------
	 * All the implicit actions below MUST be declared in the config/Coldbox.cfc in order to fire.
	 * https://coldbox.ortusbooks.com/getting-started/configuration/coldbox.cfc/configuration-directives/coldbox#implicit-event-settings
	 */

	function onAppInit( event, rc, prc ){
	}

	function onRequestStart( event, rc, prc ){
	}

	function onRequestEnd( event, rc, prc ){
	}

	function onSessionStart( event, rc, prc ){
	}

	function onSessionEnd( event, rc, prc ){
		var sessionScope     = event.getValue( "sessionReference" );
		var applicationScope = event.getValue( "applicationReference" );
	}

	function onException( event, rc, prc ){
		event.setHTTPHeader( statusCode = 500 );
		// Grab Exception From private request collection, placed by ColdBox Exception Handling
		var exception = prc.exception;
		// Place exception handler below:
	}

}