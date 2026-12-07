component extends="Base" {

	property name="CategoryService" inject="CategoryService";
	property name="PostService" inject="PostService";
	property name="UserService" inject="UserService";

	/**
	 * Default Action
	 */


	function addedit_post( event, rc, prc ){
		if( structKeyExists(rc, "save") || structKeyExists(rc, "save_draft") ){
			var isDraftSave = structKeyExists(rc, "save_draft");
			var id = rc.keyExists("id") && len(rc.id) ? rc.id : "";
			var imagePath = "";

			if( structKeyExists( form, "post_image" ) && len( trim( form.post_image ) ) ){
				var uploadDir = expandPath( "/assets/uploads" );
				if( !directoryExists( uploadDir ) ){
					directoryCreate( uploadDir, true, true );
				}
				var uploadRes = fileUpload( uploadDir, "post_image", "image/jpeg,image/png,image/gif,image/webp", "makeunique" );
				imagePath = "assets/uploads/" & uploadRes.serverFile;
			}

			var websiteLink = rc.keyExists("website_link") ? trim(rc.website_link) : "";
			var authorName = rc.keyExists("author_name") ? trim(rc.author_name) : "";
			var shortSummary = rc.keyExists("short_summary") ? trim(rc.short_summary) : "";
			var postStatus = isDraftSave ? "draft" : "published";
			PostService.postsave( rc.post_title, rc.categories, rc.post_description, id, imagePath, websiteLink, authorName, shortSummary, postStatus );
			if( isDraftSave ){
				session.flashMessage = { "type": "success", "title": "Draft Saved", "text": "Post saved as draft." };
				relocate( "post.draft_list" );
			} else {
				session.flashMessage = len( id )
					? { "type": "success", "title": "Updated", "text": "Post published successfully." }
					: { "type": "success", "title": "Added", "text": "Post added successfully." };
				relocate( "post.post_list" );
			}
		}

		if(rc.keyExists("edit")){
			var edit_post = PostService.listing_blogpost(rc.id);
			prc.edit_post = edit_post;
			var category_mapping = PostService.getmapping_data(rc.id);
			prc.category_mapping = category_mapping;
		}

		var categoryList = CategoryService.listcategory();
		prc.categoryList = categoryList;
        event.setView( "post/addedit_post" );
	}

	function post_list( event, rc, prc ){

		if(rc.keyExists("delete")){
			PostService.deletelist(rc.id);
			session.flashMessage = { "type": "success", "title": "Deleted", "text": "Data deleted successfully." };
		}

		var countofcomments = UserService.countofcomments();
		prc.countofcomments = countofcomments;

		var search = rc.keyExists( "search" ) && len( trim( rc.search ) ) ? trim( rc.search ) : "";
		var listing_post = PostService.listing_blogpost( id = "", search = search );
		prc.listing_blogpost = listing_post;
		prc.search = search;
		event.setView('post/post_list');
	}

	function draft_list( event, rc, prc ){
		if( rc.keyExists("publish") && rc.keyExists("id") && len( trim( rc.id ) ) ){
			PostService.publishDraft( trim( rc.id ) );
			session.flashMessage = { "type": "success", "title": "Published", "text": "Draft published successfully." };
			relocate( "post.draft_list" );
		}

		if( rc.keyExists("reject") && rc.keyExists("id") && len( trim( rc.id ) ) ){
			PostService.rejectDraft( trim( rc.id ) );
			session.flashMessage = { "type": "success", "title": "Rejected", "text": "Draft permanently deleted." };
			relocate( "post.draft_list" );
		}

		var search = rc.keyExists( "search" ) && len( trim( rc.search ) ) ? trim( rc.search ) : "";
		prc.drafts = PostService.listing_blogpost( id = "", search = search, postStatus = "draft" );
		prc.search = search;
		event.setView( "post/draft_list" );
	}

	/**
	 * Produce some restfulf data
	 */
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
