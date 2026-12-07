component extends="Base" {

	property name="CategoryService" inject="CategoryService";
	property name="PostService" inject="PostService";
	property name="UserService" inject="UserService";
	property name="AIService" inject="AIService";
	property name="FAQService" inject="FAQService";

	/**
	 * Default Action
	 */
	function home( event, rc, prc ){
		var titleid = rc.keyExists( "titleid" ) && len(rc.titleid) ? rc.titleid : "";
		var month = rc.keyExists( "month" ) && len(rc.month) ? rc.month : "";
		var year = rc.keyExists( "year" ) && len(rc.year) ? rc.year : "";
		var search = rc.keyExists( "search" ) && len( trim( rc.search ) ) ? trim( rc.search ) : "";
		var post_list = PostService.postlist(id = "", titleid = titleid, month = month, year = year, search = search);

		var pageSize = 5;
		var totalRecords = post_list.recordCount;
		var totalPages = totalRecords > 0 ? ceiling( totalRecords / pageSize ) : 1;
		var currentPage = rc.keyExists( "page" ) && isNumeric( rc.page ) && val( rc.page ) >= 1 ? int( val( rc.page ) ) : 1;
		if( currentPage > totalPages ){
			currentPage = totalPages;
		}
		var startRow = ( currentPage - 1 ) * pageSize + 1;

		prc.postList = post_list;
		prc.pageSize = pageSize;
		prc.currentPage = currentPage;
		prc.totalPages = totalPages;
		prc.startRow = startRow;
		prc.titleid = titleid;
		prc.month = month;
		prc.year = year;
		prc.search = search;
		var categoryList = CategoryService.listcategory();
		prc.categoryList = categoryList;
		var monthOfYear = PostService.getdate();
		prc.monthOfYear = monthOfYear;
		event.setView("main/home");
	}

	function popular( event, rc, prc ){
		if( !structKeyExists( session, "user" ) ){
			relocate( "main.login" );
		}
		prc.popularPosts = PostService.postlist( sortBy = "popular", limit = 5 );
		event.setView( "main/popular" );
	}

	function popular_category( event, rc, prc ){
		if( !structKeyExists( session, "user" ) ){
			relocate( "main.login" );
		}
		var titleid = rc.keyExists( "titleid" ) && len( trim( rc.titleid ) ) ? trim( rc.titleid ) : "";
		prc.categoryList = CategoryService.listcategory();
		prc.selectedCategoryId = titleid;
		prc.cardPosts = PostService.postlist( titleid = titleid, sortBy = "popular", limit = 5 );
		prc.emptyMessage = "No popular posts found for this category.";
		event.setView( "main/popular_category" );
	}

	function monthly_top( event, rc, prc ){
		if( !structKeyExists( session, "user" ) ){
			relocate( "main.login" );
		}
		var selectedMonth = rc.keyExists( "month" ) && len( trim( rc.month ) ) ? trim( rc.month ) : "";
		var selectedYear = rc.keyExists( "year" ) && len( trim( rc.year ) ) ? trim( rc.year ) : "";
		prc.monthOfYear = PostService.getdate();
		prc.selectedMonth = selectedMonth;
		prc.selectedYear = selectedYear;
		prc.cardPosts = PostService.postlist( month = selectedMonth, year = selectedYear, sortBy = "popular", limit = 10 );
		prc.emptyMessage = "No popular posts found for the selected month.";
		event.setView( "main/monthly_top" );
	}

	function latest( event, rc, prc ){
		if( !structKeyExists( session, "user" ) ){
			relocate( "main.login" );
		}
		prc.cardPosts = PostService.postlist( sortBy = "recent", limit = 5 );
		prc.emptyMessage = "No recent posts found.";
		event.setView( "main/latest" );
	}

	function faq( event, rc, prc ){
		prc.isLoggedIn = structKeyExists( session, "user" );
		event.setView( "main/faq" );
	}

	function faq_ask( event, rc, prc ){
		if( !structKeyExists( session, "user" ) ){
			return event.renderData( type="json", data={ "success": false, "error": "Please log in to ask a question." }, statusCode=401 );
		}
		if( !structKeyExists( variables, "AIService" ) ){
			variables.AIService = getInstance( "AIService" );
		}
		if( !structKeyExists( variables, "FAQService" ) ){
			variables.FAQService = getInstance( "FAQService" );
		}
		var question = rc.keyExists( "question" ) ? trim( rc.question ) : "";
		if( !len( question ) ){
			return event.renderData( type="json", data={ "success": false, "error": "Please enter a question." } );
		}

		// Build strict database-only context from categories and published posts
		var cats = CategoryService.listcategory();
		var catNames = [];
		for( var c in cats ){
			arrayAppend( catNames, c.category_title );
		}
		var posts = PostService.postlist( sortBy = "recent" );
		var lines = [
			"Available Categories (" & arrayLen( catNames ) & "): " & arrayToList( catNames, ", " ),
			"Total Published Posts: " & posts.recordCount,
			"Published Blog Posts:"
		];
		for( var p in posts ){
			var rawDesc = structKeyExists( p, "post_description" ) && len( trim( p.post_description ) ) ? p.post_description : ( p.short_description ?: "" );
			var cleanDesc = left( trim( reReplace( rawDesc, "<[^>]*>", " ", "all" ) ), 500 );
			arrayAppend( lines, "- Title: " & p.post_title & " | Categories: " & p.category & " | Comments: " & val( p.comment_count ) & " | Details: " & cleanDesc );
		}
		var dbContext = arrayToList( lines, chr(10) );

		var res = AIService.answerFromDatabase( question, dbContext );
		if( res.success ){
			var uid = structKeyExists( session, "userId" ) ? session.userId : "";
			var uname = structKeyExists( session, "username" ) ? session.username : session.user;
			FAQService.saveQuestion( uid, uname, question, res.answer );
		}
		return event.renderData( type="json", data=res );
	}

	function login( event, rc, prc ){
		if(structKeyExists(rc, "username") && len(rc.username)){
			var password = hash("#rc.password#", "SHA-256", "UTF-8");
			var userdetails = UserService.getUser(rc.username, password);
			prc.userdetails = userdetails;
			if(userdetails.recordCount){
				session.user = userdetails.role;
				session.userId = userdetails.id;
				session.username = userdetails.username;

				if(userdetails.role == 'admin'){
					relocate('admin.admin_home');
				}
				else if(userdetails.role == 'user'){
					relocate('main.home');
				}
			}
			var usererror = "Username & password doesn't match.";
		    rc.usererror = usererror;
			relocate(event="main.login", persist="usererror")
		}
	}

	function sign_up( event, rc, prc ){
		if(structKeyExists(rc, "sign-in")){
			var password = hash("#rc.password#", "SHA-256", "UTF-8");
			UserService.userRegistration(rc.username, password);
			session.flashMessage = { "type": "success", "title": "Registered", "text": "Account created successfully. You can now log in." };
		}
		event.setView("main/sign_up");
	}

	function blogdetails( event, rc, prc ){
		var postid = rc.keyExists( "postid" ) && len( trim( rc.postid ) ) ? trim( rc.postid ) : "";
		if( !len( postid ) ){
			prc.blog = queryNew( "" );
			prc.comments = queryNew( "" );
			prc.postNotFound = true;
			event.setHTTPHeader( statusCode="404", statusText="Not Found" );
			event.setView( "main/blogdetails" );
			return;
		}

		var currentUserId = structKeyExists( session, "userId" ) ? session.userId : "";
		var blog = PostService.blogpostlist( postid );
		prc.blog = blog;
		var comments = PostService.getcomments( postid, currentUserId );
		prc.comments = comments;

		if( !blog.recordCount ){
			prc.postNotFound = true;
			event.setHTTPHeader( statusCode="404", statusText="Not Found" );
			event.setView( "main/blogdetails" );
			return;
		}

		if( structKeyExists( rc, "likeComment" ) && len( trim( rc.likeComment ) ) ){
			if( !structKeyExists( session, "userId" ) || !len( trim( session.userId ) ) ){
				session.flashMessage = { "type": "info", "title": "Login Required", "text": "Please log in to like comments." };
				relocate( event="main.login" );
			}
			var likeRes = UserService.likeComment( trim( rc.likeComment ), session.userId );
			session.flashMessage = likeRes.liked
				? { "type": "success", "title": "Liked", "text": "You liked this comment." }
				: { "type": "info", "title": "Unliked", "text": "Like removed." };
			relocate( event="main.blogdetails?postid=#postid###comments-section" );
		}

		if( structKeyExists( rc, "deleteComment" ) && len( trim( rc.deleteComment ) ) ){
			UserService.deletecomment( trim( rc.deleteComment ) );
			session.flashMessage = { "type": "success", "title": "Deleted", "text": "Comment deleted successfully." };
			relocate( event="main.blogdetails?postid=#postid#" );
		}

		if( structKeyExists( rc, "updateComment" ) && structKeyExists( rc, "commentId" ) && len( trim( rc.commentId ) ) ){
			UserService.updatecomment( rc.name, rc.email, rc.website, rc.comments, trim( rc.commentId ) );
			session.flashMessage = { "type": "success", "title": "Updated", "text": "Comment updated successfully." };
			relocate( event="main.blogdetails?postid=#postid#" );
		}

		if( structKeyExists( rc, "editComment" ) && len( trim( rc.editComment ) ) ){
			prc.editComment = UserService.getCommentById( trim( rc.editComment ), postid );
		}

		if( structKeyExists( rc, "comment" ) && !structKeyExists( rc, "edit" ) ){
			UserService.savecomments( postid, rc.name, rc.email, rc.website, rc.comments );
			session.flashMessage = { "type": "success", "title": "Added", "text": "Comment posted successfully." };
			relocate( event="main.blogdetails?postid=#postid#" );
		}
		event.setView( "main/blogdetails" );
	}

	function notFound( event, rc, prc ){
		event.setHTTPHeader( statusCode="404", statusText="Not Found" );
		event.setView( "main/notFound" );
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
