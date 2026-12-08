component extends="Base" {

	property name="CategoryService" inject="CategoryService";
	property name="PostService" inject="PostService";
	property name="UserService" inject="UserService";
	property name="AIService" inject="AIService";
	property name="FAQService" inject="FAQService";

    function admin_home( event, rc, prc ){
        var totalblog_list = PostService.getallblog();
        prc.totalblog_list = totalblog_list;
        prc.recentComments = PostService.getcomments( postid = "", limit = 5 );
        event.setView('admin/admin_home');
    }

    function ai_writer( event, rc, prc ){
        if( !structKeyExists( session, "user" ) || session.user NEQ "admin" ){
            relocate( "main.home" );
        }
        if( !structKeyExists( variables, "AIService" ) ){
            variables.AIService = getInstance( "AIService" );
        }
        prc.categoryList = CategoryService.listcategory();
        prc.popularIdeas = PostService.postlist( sortBy = "popular", limit = 3 );
        prc.isAiConfigured = AIService.isConfigured();
        prc.topic = rc.keyExists( "topic" ) ? trim( rc.topic ) : "";
        prc.tone = rc.keyExists( "tone" ) && len( trim( rc.tone ) ) ? trim( rc.tone ) : "Professional";
        prc.length = rc.keyExists( "length" ) && len( trim( rc.length ) ) ? trim( rc.length ) : "Medium";
        prc.draftTitle = rc.keyExists( "draftTitle" ) ? trim( rc.draftTitle ) : "";
        prc.draftDescription = rc.keyExists( "draftDescription" ) ? trim( rc.draftDescription ) : "";
        prc.selectedCategories = rc.keyExists( "categories" ) ? trim( rc.categories ) : "";
        prc.aiError = "";
        prc.aiSuccess = "";

        if( structKeyExists( rc, "generateDraft" ) ){
            if( !len( prc.topic ) ){
                prc.aiError = "Please enter a topic to generate a blog draft.";
            } else {
                var res = AIService.generateBlogDraft( prc.topic, prc.tone, prc.length );
                if( res.success ){
                    prc.draftTitle = res.title;
                    prc.draftDescription = res.description;
                    prc.aiSuccess = "AI draft generated! Review or edit below before publishing.";
                } else {
                    prc.aiError = res.error;
                }
            }
        } else if( structKeyExists( rc, "publishDraft" ) ){
            if( !len( prc.draftTitle ) || !len( prc.draftDescription ) || !len( prc.selectedCategories ) ){
                prc.aiError = "Title, at least one category, and content are required to publish.";
            } else {
                var aiAuthorName = rc.keyExists( "authorName" ) && len( trim( rc.authorName ) ) ? trim( rc.authorName ) : "AI Assistant";
                var aiShortSummary = rc.keyExists( "shortSummary" ) && len( trim( rc.shortSummary ) ) ? trim( rc.shortSummary ) : left( trim( reReplace( prc.draftDescription, "<[^>]+>", "", "all" ) ), 250 );
                PostService.postsave( prc.draftTitle, prc.selectedCategories, prc.draftDescription, "", "", "", aiAuthorName, aiShortSummary, "draft" );
                prc.aiSuccess = "AI draft saved to Drafts for admin review!";
                prc.draftTitle = "";
                prc.draftDescription = "";
                prc.selectedCategories = "";
                prc.topic = "";
            }
        }

        event.setView( "admin/ai_writer" );
    }

    function ai_generate( event, rc, prc ){
        if( !structKeyExists( session, "user" ) || session.user NEQ "admin" ){
            return event.renderData( type="json", data={ "success": false, "error": "Please sign in as admin to continue." }, statusCode=401 );
        }
        if( !structKeyExists( variables, "AIService" ) ){
            variables.AIService = getInstance( "AIService" );
        }
        var topic = rc.keyExists( "topic" ) ? trim( rc.topic ) : "";
        var tone = rc.keyExists( "tone" ) && len( trim( rc.tone ) ) ? trim( rc.tone ) : "Professional";
        var length = rc.keyExists( "length" ) && len( trim( rc.length ) ) ? trim( rc.length ) : "Medium";

        if( !len( topic ) ){
            return event.renderData( type="json", data={ "success": false, "error": "Please enter a topic to generate a blog draft." } );
        }
        var res = AIService.generateBlogDraft( topic, tone, length );
        if( res.success ){
            res.relatedCount = PostService.postlist( search = topic ).recordCount;
        }
        return event.renderData( type="json", data=res );
    }

    function ai_publish( event, rc, prc ){
        if( !structKeyExists( session, "user" ) || session.user NEQ "admin" ){
            return event.renderData( type="json", data={ "success": false, "error": "Please sign in as admin to continue." }, statusCode=401 );
        }
        var draftTitle = rc.keyExists( "draftTitle" ) ? trim( rc.draftTitle ) : "";
        var draftDescription = rc.keyExists( "draftDescription" ) ? trim( rc.draftDescription ) : "";
        var selectedCategories = rc.keyExists( "categories" ) ? trim( rc.categories ) : "";

        if( !len( draftTitle ) || !len( selectedCategories ) || !len( draftDescription ) ){
            return event.renderData( type="json", data={ "success": false, "error": "Title, at least one category, and content are required to publish." } );
        }
        var aiAuthorName = rc.keyExists( "authorName" ) && len( trim( rc.authorName ) ) ? trim( rc.authorName ) : "AI Assistant";
        var aiShortSummary = rc.keyExists( "shortSummary" ) && len( trim( rc.shortSummary ) ) ? trim( rc.shortSummary ) : left( trim( reReplace( draftDescription, "<[^>]+>", "", "all" ) ), 250 );
        PostService.postsave( draftTitle, selectedCategories, draftDescription, "", "", "", aiAuthorName, aiShortSummary, "draft" );
        return event.renderData( type="json", data={ "success": true, "message": "AI post saved to Drafts for admin review!" } );
    }

    function ai_popular_ideas( event, rc, prc ){
        if( !structKeyExists( session, "user" ) || session.user NEQ "admin" ){
            return event.renderData( type="json", data={ "success": false, "error": "Unauthorized." }, statusCode=401 );
        }
        var allPopular = PostService.postlist( sortBy = "popular" );
        var total = allPopular.recordCount;
        var items = [];
        var offset = val( rc.keyExists( "offset" ) ? rc.offset : 0 );
        var pageSize = 3;

        if( total > 0 ){
            var startIdx = ( offset MOD total );
            var count = min( pageSize, total );
            for( var i = 0; i < count; i++ ){
                var rowNum = ( ( startIdx + i ) MOD total ) + 1;
                arrayAppend( items, {
                    "title": allPopular.post_title[ rowNum ],
                    "comments": val( allPopular.comment_count[ rowNum ] )
                } );
            }
            offset = ( startIdx + count ) MOD total;
        }
        return event.renderData( type="json", data={ "success": true, "items": items, "nextOffset": offset } );
    }

    function faq_questions( event, rc, prc ){
        if( !structKeyExists( session, "user" ) || session.user NEQ "admin" ){
            relocate( "main.home" );
        }
        if( !structKeyExists( variables, "FAQService" ) ){
            variables.FAQService = getInstance( "FAQService" );
        }
        prc.questions = FAQService.listQuestions();
        event.setView( "admin/faq_questions" );
    }

    function leaderboard( event, rc, prc ){
        if( !structKeyExists( session, "user" ) || session.user NEQ "admin" ){
            relocate( "main.home" );
        }

        var sortBy = rc.keyExists( "sortBy" ) && len( trim( rc.sortBy ) ) ? trim( rc.sortBy ) : "xp";
        var limit = rc.keyExists( "limit") && isNumeric( rc.limit ) ? int( rc.limit ) : 50;

        prc.sortBy = sortBy;
        prc.limit = limit;

        // Set the label for display
        if( sortBy EQ "xp" ){
            prc.sortLabel = "XP Points";
        } else {
            prc.sortLabel = "Day Streak";
        }

        // Get the appropriate leaderboard data
        // For XP sorting, we use existing getLeaderboard which sorts by total_xp DESC
        // For streak sorting, we need to get leaders and sort by current_streak
        if( sortBy EQ "streak" ){
            // Get all leaders first
            var allLeaders = QuizService.getLeaderboard( limit = 100 );
            prc.leaders = allLeaders;
            // Sort by current_streak DESC, then total_xp DESC
            // We'll handle this in the view or re-sort
            prc.sortBy = "streak";
            prc.sortLabel = "Day Streak";
        } else {
            prc.leaders = QuizService.getLeaderboard( limit = limit );
            prc.sortLabel = "XP Points";
        }

        prc.currentUserTotalXp = structKeyExists( session, "userId" ) && len( trim( session.userId ) )
            ? QuizService.getUserTotalXp( session.userId )
            : 0;

        event.setView( "admin/leaderboard" );
    }

    function bloglist( event, rc, prc ){
		if(rc.keyExists("delete")){
			UserService.deletecomment(rc.id);
			session.flashMessage = { "type": "success", "title": "Deleted", "text": "Comment deleted successfully." };
		}

		if(rc.keyExists("id")){
			var commentlist = UserService.listcomments(rc.id);
		    prc.commentlist = commentlist;
		}
		event.setView("admin/bloglist");
	}

	// function commentedit( event, rc, prc ){
	// 	if(rc.keyExists("edit")){
	// 		var editcomment = UserService.listcomments(rc.edit);
	// 		prc.editcomment = editcomment;
	// 	}

	// 	if(structKeyExists(rc, "edit") && structKeyExists(rc, "comments")){
    //         // writeDump(rc);abort;
    //         var id = rc.keyExists("edit") && len(rc.edit)? rc.edit: 0;
	// 		UserService.updatecomment(rc.name, rc.email, rc.website, rc.comments, id);
	// 	}
	// 	event.setView("admin/commentedit");
	// }
}