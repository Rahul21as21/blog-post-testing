component extends="Base" {

	property name="CategoryService" inject="CategoryService";
	property name="PostService" inject="PostService";
	property name="UserService" inject="UserService";
	property name="AIService" inject="AIService";
	property name="FAQService" inject="FAQService";
	property name="QuizService" inject="QuizService";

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
				session.nickname = len( trim( userdetails.nickname ) ) ? trim( userdetails.nickname ) : userdetails.username;
				session.profilePhoto = userdetails.profile_photo;
				session.address = userdetails.address;
				session.state = userdetails.state;
				session.country = userdetails.country;
				session.bio = userdetails.bio;
				if( !structKeyExists( variables, "QuizService" ) ){
					variables.QuizService = getInstance( "QuizService" );
				}
				var streakInfo = QuizService.recordUserLogin( userdetails.id, userdetails.username );
				session.loginStreak = streakInfo.currentStreak;
				session.streakPoints = streakInfo.streakPoints;
				session.streakXp = streakInfo.streakXp;

				// Initialize user achievements if not exist
				initUserAchievements(userdetails.id);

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

	function initUserAchievements( required string userId ){
		var options = { datasource: "blogpost" };

		// Login Streak Milestones (1 Streak Pt = 2 XP)
		var defaultAchievements = [
			{ id: "streak_3d", name: "3-Day Streak", description: "Log in for 3 days (1 Streak Pt = 2 XP)", target: 3, gems: 1 },
			{ id: "streak_10d", name: "10-Day Streak", description: "Log in for 10 days (3 Streak Pts = 6 XP)", target: 10, gems: 3 },
			{ id: "streak_15d", name: "15-Day Streak", description: "Log in for 15 days (6 Streak Pts = 12 XP)", target: 15, gems: 6 },
			{ id: "streak_20d", name: "20-Day Streak", description: "Log in for 20 days (10 Streak Pts = 20 XP)", target: 20, gems: 10 },
			{ id: "streak_30d", name: "30-Day Streak", description: "Log in for 30 days (18 Streak Pts = 36 XP)", target: 30, gems: 18 },
			{ id: "streak_45d", name: "45-Day Streak", description: "Log in for 45 days (30 Streak Pts = 60 XP)", target: 45, gems: 30 },
			{ id: "streak_60d", name: "60-Day Streak", description: "Log in for 60 days (45 Streak Pts = 90 XP)", target: 60, gems: 45 },
			{ id: "streak_85d", name: "85-Day Streak", description: "Log in for 85 days (70 Streak Pts = 140 XP)", target: 85, gems: 70 },
			{ id: "streak_100d", name: "100-Day Streak", description: "Log in for 100 days (90 Streak Pts = 180 XP)", target: 100, gems: 90 },
			{ id: "streak_150d", name: "150-Day Streak", description: "Log in for 150 days (110 Streak Pts = 220 XP)", target: 150, gems: 110 },
			{ id: "streak_200d", name: "200-Day Streak", description: "Log in for 200 days (125 Streak Pts = 250 XP)", target: 200, gems: 125 },
			{ id: "streak_300d", name: "300-Day Streak", description: "Log in for 300 days (145 Streak Pts = 290 XP)", target: 300, gems: 145 },
			{ id: "streak_400d", name: "400-Day Streak", description: "Log in for 400 days (165 Streak Pts = 330 XP)", target: 400, gems: 165 },
			{ id: "streak_500d", name: "500-Day Streak", description: "Log in for 500 days (250 Streak Pts = 500 XP)", target: 500, gems: 250 }
		];

		// Remove legacy non-streak placeholder achievements
		queryExecute(
			"DELETE FROM user_achievements WHERE userId = :userId AND achievement_id NOT LIKE 'streak_%'",
			{ userId: { value: arguments.userId, cfsqltype: "cf_sql_varchar" } },
			options
		);

		for( var ach in defaultAchievements ){
			var checkSql = "SELECT COUNT(*) as cnt FROM user_achievements WHERE userId = :userId AND achievement_id = :achId";
			var check = queryExecute( checkSql, {
				userId: { value: arguments.userId, cfsqltype: "cf_sql_varchar" },
				achId: { value: ach.id, cfsqltype: "cf_sql_varchar" }
			}, options );

			if( check.cnt == 0 ){
				// Get current progress for this achievement
				var progress = getAchievementProgress( arguments.userId, ach.id );

				var insertSql = "
					INSERT INTO user_achievements (id, userId, achievement_id, achievement_name, achievement_description, target_value, current_progress, gem_reward, is_claimed, created_at)
					VALUES ( :id, :userId, :achId, :name, :desc, :target, :progress, :gems, false, NOW() )
				";
				queryExecute( insertSql, {
					id: { value: createUUID(), cfsqltype: "cf_sql_varchar" },
					userId: { value: arguments.userId, cfsqltype: "cf_sql_varchar" },
					achId: { value: ach.id, cfsqltype: "cf_sql_varchar" },
					name: { value: ach.name, cfsqltype: "cf_sql_varchar" },
					desc: { value: ach.description, cfsqltype: "cf_sql_varchar" },
					target: { value: ach.target, cfsqltype: "cf_sql_integer" },
					progress: { value: progress, cfsqltype: "cf_sql_integer" },
					gems: { value: ach.gems, cfsqltype: "cf_sql_integer" }
				}, options );
			}
		}
	}

	function getAchievementProgress( required string userId, required string achievementId ){
		var options = { datasource: "blogpost" };

		if( achievementId == "destroy_100_townhalls" ){
			// Count quizzes where score = total (perfect) - representing "destroying" quizzes
			var sql = "SELECT COUNT(*) as cnt FROM quiz_attempts WHERE userId = :userId AND score = totalQuestions";
			var res = queryExecute( sql, { userId: { value: arguments.userId, cfsqltype: "cf_sql_varchar" } }, options );
			return val( res.cnt );
		}
		else if( achievementId == "win_50_battles" ){
			// Count quizzes completed
			var sql = "SELECT COUNT(*) as cnt FROM quiz_attempts WHERE userId = :userId";
			var res = queryExecute( sql, { userId: { value: arguments.userId, cfsqltype: "cf_sql_varchar" } }, options );
			return val( res.cnt );
		}
		if( left( achievementId, 7 ) == "streak_" || achievementId == "reach_streak_30" ){
			// Current login streak
			if( !structKeyExists( variables, "QuizService" ) ){
				variables.QuizService = getInstance( "QuizService" );
			}
			var streakInfo = QuizService.getUserStreak( arguments.userId );
			return val( streakInfo.currentStreak );
		}
		else if( achievementId == "earn_1000_xp" ){
			// Total XP earned
			if( !structKeyExists( variables, "QuizService" ) ){
				variables.QuizService = getInstance( "QuizService" );
			}
			return val( QuizService.getUserTotalXp( arguments.userId ) );
		}
		else if( achievementId == "complete_25_quizzes" ){
			// Same as win_50_battles but different target
			var sql = "SELECT COUNT(*) as cnt FROM quiz_attempts WHERE userId = :userId";
			var res = queryExecute( sql, { userId: { value: arguments.userId, cfsqltype: "cf_sql_varchar" } }, options );
			return val( res.cnt );
		}
		else if( achievementId == "perfect_quiz_10" ){
			// Perfect quizzes
			var sql = "SELECT COUNT(*) as cnt FROM quiz_attempts WHERE userId = :userId AND score = totalQuestions";
			var res = queryExecute( sql, { userId: { value: arguments.userId, cfsqltype: "cf_sql_varchar" } }, options );
			return val( res.cnt );
		}
		return 0;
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


	function quiz_generate( event, rc, prc ){
		var postid = rc.keyExists( "postid" ) ? trim( rc.postid ) : "";
		if( !len( postid ) ){
			return event.renderData( type="json", data={ "success": false, "error": "Post ID is required." } );
		}
		if( !structKeyExists( variables, "QuizService" ) ){
			variables.QuizService = getInstance( "QuizService" );
		}
		if( !structKeyExists( variables, "AIService" ) ){
			variables.AIService = getInstance( "AIService" );
		}
		var blog = PostService.blogpostlist( postid );
		if( !blog.recordCount ){
			return event.renderData( type="json", data={ "success": false, "error": "Published post not found." }, statusCode=404 );
		}

		var cached = QuizService.getCachedQuiz( postid );
		var questions = [];
		if( cached.found ){
			questions = cached.questions;
		} else {
			var gen = AIService.generatePostQuiz( blog.post_title, blog.post_description, blog.category_title ?: "General" );
			if( !gen.success ){
				return event.renderData( type="json", data=gen );
			}
			questions = gen.questions;
			QuizService.saveCachedQuiz( postid, questions );
		}

		// Strip correctIndex before sending to browser
		var publicQuestions = [];
		for( var qItem in questions ){
			arrayAppend( publicQuestions, {
				"question": qItem.question,
				"difficulty": qItem.difficulty ?: "Medium",
				"options": qItem.options
			} );
		}

		var attemptInfo = { "completed": false, "score": 0, "total": arrayLen( questions ), "xpEarned": 0 };
		if( structKeyExists( session, "userId" ) && len( trim( session.userId ) ) ){
			var att = QuizService.getUserAttempt( postid, session.userId );
			if( att.recordCount ){
				attemptInfo = {
					"completed": true,
					"score": val( att.score ),
					"total": val( att.totalQuestions ),
					"xpEarned": val( att.xpEarned )
				};
			}
		}

		return event.renderData( type="json", data={
			"success": true,
			"isLoggedIn": structKeyExists( session, "user" ),
			"questions": publicQuestions,
			"attempt": attemptInfo
		} );
	}

	function quiz_submit( event, rc, prc ){
		if( !structKeyExists( session, "user" ) || !structKeyExists( session, "userId" ) || !len( trim( session.userId ) ) ){
			return event.renderData( type="json", data={ "success": false, "error": "Please log in to submit your quiz and earn XP." }, statusCode=401 );
		}
		if( !structKeyExists( variables, "QuizService" ) ){
			variables.QuizService = getInstance( "QuizService" );
		}
		var postid = rc.keyExists( "postid" ) ? trim( rc.postid ) : "";
		if( !len( postid ) ){
			return event.renderData( type="json", data={ "success": false, "error": "Post ID is required." } );
		}
		var cached = QuizService.getCachedQuiz( postid );
		if( !cached.found || !arrayLen( cached.questions ) ){
			return event.renderData( type="json", data={ "success": false, "error": "Quiz not found for this post. Please generate it first." } );
		}

		var existing = QuizService.getUserAttempt( postid, session.userId );
		if( existing.recordCount ){
			return event.renderData( type="json", data={
				"success": false,
				"alreadyCompleted": true,
				"error": "You already completed this quiz and earned " & val( existing.xpEarned ) & " XP!"
			} );
		}

		var blog = PostService.blogpostlist( postid );
		var catTitle = blog.recordCount && len( trim( blog.category_title ) ) ? trim( blog.category_title ) : "General";

		var questions = cached.questions;
		var score = 0;
		var results = [];
		for( var i = 1; i <= arrayLen( questions ); i++ ){
			var qItem = questions[ i ];
			var ansKey = "a" & ( i - 1 );
			var selectedIdx = rc.keyExists( ansKey ) && isNumeric( rc[ ansKey ] ) ? int( val( rc[ ansKey ] ) ) : -1;
			var correctIdx = int( val( qItem.correctIndex ) );
			var isCorrect = ( selectedIdx EQ correctIdx );
			if( isCorrect ){
				score++;
			}
			arrayAppend( results, {
				"selectedIndex": selectedIdx,
				"correctIndex": correctIdx,
				"isCorrect": isCorrect,
				"explanation": qItem.explanation ?: ""
			} );
		}

		var totalQ = arrayLen( questions );
		var xpEarned = ( score * 20 ) + ( score EQ totalQ ? 10 : 0 );
		var uname = structKeyExists( session, "username" ) && len( trim( session.username ) ) ? session.username : session.user;
		QuizService.saveAttempt( postid, session.userId, uname, catTitle, score, totalQ, xpEarned );
		var totalUserXp = QuizService.getUserTotalXp( session.userId );

		return event.renderData( type="json", data={
			"success": true,
			"score": score,
			"total": totalQ,
			"xpEarned": xpEarned,
			"totalUserXp": totalUserXp,
			"categoryTitle": catTitle,
			"results": results
		} );
	}

	function leaderboard( event, rc, prc ){
		if( !structKeyExists( variables, "QuizService" ) ){
			variables.QuizService = getInstance( "QuizService" );
		}
		var selectedCategory = rc.keyExists( "category" ) ? trim( rc.category ) : "";
		prc.categoryList = CategoryService.listcategory();
		prc.selectedCategory = selectedCategory;
		prc.leaders = QuizService.getLeaderboard( categoryTitle = selectedCategory, limit = 25 );
		prc.currentUserTotalXp = structKeyExists( session, "userId" ) && len( trim( session.userId ) )
			? QuizService.getUserTotalXp( session.userId )
			: 0;
		prc.currentUserStreak = structKeyExists( session, "userId" ) && len( trim( session.userId ) )
			? QuizService.getUserStreak( session.userId )
			: { "currentStreak": 0, "streakPoints": 0, "streakXp": 0 };
		event.setView( "main/leaderboard" );
	}

	function updateProfile( event, rc, prc ){
		if( !structKeyExists( session, "userId" ) || !len( trim( session.userId ) ) ){
			return event.renderData( type="json", data={ "success": false, "error": "Please log in to update profile." }, statusCode=401 );
		}

		var nickname = rc.keyExists( "nickname" ) && len( trim( rc.nickname ) ) ? trim( rc.nickname ) : ( structKeyExists( session, "username" ) ? session.username : "" );
		var profilePhoto = structKeyExists( session, "profilePhoto" ) ? session.profilePhoto : "";
		if( structKeyExists( form, "profilePhoto" ) && len( trim( form.profilePhoto ) ) && fileExists( form.profilePhoto ) ){
			profilePhoto = toBase64( fileReadBinary( form.profilePhoto ) );
		}
		var address = rc.keyExists( "address" ) ? trim( rc.address ) : "";
		var state = rc.keyExists( "state" ) ? trim( rc.state ) : "";
		var country = rc.keyExists( "country" ) ? trim( rc.country ) : "";
		var bio = rc.keyExists( "bio" ) ? trim( rc.bio ) : "";

		UserService.updateProfile( userId = session.userId, nickname = nickname, profilePhoto = profilePhoto, address = address, state = state, country = country, bio = bio );

		// Update session variables
		session.nickname = nickname;
		session.profilePhoto = profilePhoto;
		session.address = address;
		session.state = state;
		session.country = country;
		session.bio = bio;

		return event.renderData( type="json", data={
			"success": true,
			"message": "Profile updated successfully.",
			"nickname": nickname,
			"profilePhoto": profilePhoto,
			"address": address,
			"state": state,
			"country": country,
			"bio": bio
		} );
	}

	function claimStreak( event, rc, prc ){
		if( !structKeyExists( session, "userId" ) || !len( trim( session.userId ) ) ){
			return event.renderData( type="json", data={ "success": false, "error": "Please log in to claim streak." }, statusCode=401 );
		}

		// Check if streak already claimed today
		var streakInfo = QuizService.getUserStreak( session.userId );
		var currentStreak = val( streakInfo.currentStreak );
		var claimedToday = structKeyExists( session, "streakClaimedDate" ) AND session.streakClaimedDate EQ dateFormat( now(), "yyyy-mm-dd" );

		if( claimedToday ){
			return event.renderData( type="json", data={
				"success": false,
				"error": "Your streak points have already been claimed for today."
			} );
		}

		// Calculate and add streak points
		var sPoints = QuizService.calculateStreakPoints( currentStreak );
		var sXp = sPoints * 2;

		// Get current total XP
		var currentTotalXp = QuizService.getUserTotalXp( session.userId );
		var newTotalXp = currentTotalXp + sXp;

		// Update streak as claimed for today
		session.streakClaimedDate = dateFormat( now(), "yyyy-mm-dd" );

		// Add streak XP to user's total - we'll track this by updating the user's streakXp
		// The streak points are already in session.streakXp from login, now we add to total

		return event.renderData( type="json", data={
			"success": true,
			"claimedPoints": sPoints,
			"claimedXp": sXp,
			"newTotalXp": newTotalXp,
			"message": "Streak points claimed successfully! " & sPoints & " points (" & sXp & " XP) added to your total."
		} );
	}

	function getAchievements( event, rc, prc ){
		if( !structKeyExists( session, "userId" ) || !len( trim( session.userId ) ) ){
			return event.renderData( type="json", data={ "success": false, "error": "Please log in to view achievements." }, statusCode=401 );
		}

		var options = { datasource: "blogpost" };
		initUserAchievements( session.userId );
		var sql = "SELECT * FROM user_achievements WHERE userId = :userId ORDER BY target_value ASC";
		var achievements = queryExecute( sql, { userId: { value: session.userId, cfsqltype: "cf_sql_varchar" } }, options );

		var achList = [];
		// Update progress for each achievement before returning
		for( var i = 1; i <= achievements.recordCount; i++ ){
			var ach = queryGetRow( achievements, i );
			var newProgress = getAchievementProgress( session.userId, ach.achievement_id );

			if( newProgress != ach.current_progress ){
				var updateSql = "UPDATE user_achievements SET current_progress = :progress WHERE id = :id";
				queryExecute( updateSql, {
					progress: { value: newProgress, cfsqltype: "cf_sql_integer" },
					id: { value: ach.id, cfsqltype: "cf_sql_varchar" }
				}, options );
				ach.current_progress = newProgress;
			}
			if( ach.is_claimed AND val( ach.current_progress ) < val( ach.target_value ) ){
				queryExecute(
					"UPDATE user_achievements SET is_claimed = 0, claimed_at = NULL WHERE id = :id",
					{ id: { value: ach.id, cfsqltype: "cf_sql_varchar" } },
					options
				);
				ach.is_claimed = false;
			}
			arrayAppend( achList, {
				"id": ach.id,
				"achievement_id": ach.achievement_id,
				"achievement_name": ach.achievement_name,
				"achievement_description": ach.achievement_description,
				"target_value": val( ach.target_value ),
				"current_progress": val( ach.current_progress ),
				"gem_reward": val( ach.gem_reward ),
				"is_claimed": ( ach.is_claimed ? true : false ),
				"can_claim": ( val( ach.current_progress ) >= val( ach.target_value ) AND !ach.is_claimed )
			} );
		}

		return event.renderData( type="json", data={ "success": true, "achievements": achList } );
	}

	function claimAchievement( event, rc, prc ){
		if( !structKeyExists( session, "userId" ) || !len( trim( session.userId ) ) ){
			return event.renderData( type="json", data={ "success": false, "error": "Please log in to claim achievement." }, statusCode=401 );
		}

		var achievementId = rc.keyExists( "achievementId" ) ? trim( rc.achievementId ) : "";
		if( !len( achievementId ) ){
			return event.renderData( type="json", data={ "success": false, "error": "Achievement ID required." }, statusCode=400 );
		}

		var options = { datasource: "blogpost" };
		var sql = "SELECT * FROM user_achievements WHERE id = :id AND userId = :userId";
		var ach = queryExecute( sql, {
			id: { value: achievementId, cfsqltype: "cf_sql_varchar" },
			userId: { value: session.userId, cfsqltype: "cf_sql_varchar" }
		}, options );

		if( !ach.recordCount ){
			return event.renderData( type="json", data={ "success": false, "error": "Achievement not found." }, statusCode=404 );
		}

		if( ach.is_claimed ){
			return event.renderData( type="json", data={ "success": false, "error": "This achievement has already been claimed." } );
		}

		var currentProgress = getAchievementProgress( session.userId, ach.achievement_id );
		if( currentProgress < ach.target_value ){
			return event.renderData( type="json", data={ "success": false, "error": "You haven't reached the target for this achievement yet." } );
		}

		// Mark as claimed
		var updateSql = "UPDATE user_achievements SET is_claimed = true, claimed_at = NOW() WHERE id = :id";
		queryExecute( updateSql, { id: { value: achievementId, cfsqltype: "cf_sql_varchar" } }, options );

		// Award Streak Points and Streak XP (1 Streak Pt = 2 XP) only upon claiming
		var ptsEarned = val( ach.gem_reward );
		var xpEarned = ptsEarned * 2;
		queryExecute(
			"UPDATE user_login_streaks SET streakPoints = streakPoints + :pts, streakXp = streakXp + :xp, updatedAt = NOW() WHERE userId = :userId",
			{
				pts: { value: int( ptsEarned ), cfsqltype: "cf_sql_integer" },
				xp: { value: int( xpEarned ), cfsqltype: "cf_sql_integer" },
				userId: { value: session.userId, cfsqltype: "cf_sql_varchar" }
			},
			options
		);
		session.streakPoints = ( structKeyExists( session, "streakPoints" ) ? val( session.streakPoints ) : 0 ) + ptsEarned;
		session.streakXp = ( structKeyExists( session, "streakXp" ) ? val( session.streakXp ) : 0 ) + xpEarned;

		var currentTotalXp = QuizService.getUserTotalXp( session.userId );
		var newTotalXp = currentTotalXp;

		// Note: In a full implementation, you'd update a gems column or xp_log table
		// For now, we return the reward info

		return event.renderData( type="json", data={
			"success": true,
			"claimedGems": ach.gem_reward,
			"newTotalXp": newTotalXp,
			"message": "Achievement claimed! You earned " & ach.gem_reward & " gems (" & ach.gem_reward & " XP)."
		} );
	}

	function getUserStats( event, rc, prc ){
		if( !structKeyExists( session, "userId" ) || !len( trim( session.userId ) ) ){
			return event.renderData( type="json", data={ "success": false, "error": "Please log in to view stats." }, statusCode=401 );
		}

		var options = { datasource: "blogpost" };

		// Get quiz stats
		var quizSql = "SELECT COUNT(*) as quizzes_taken, SUM(score) as total_correct, SUM(totalQuestions) as total_questions, SUM(xpEarned) as total_xp FROM quiz_attempts WHERE userId = :userId";
		var quizStats = queryExecute( quizSql, { userId: { value: session.userId, cfsqltype: "cf_sql_varchar" } }, options );

		// Get claimed gems total
		var gemsSql = "SELECT SUM(gem_reward) as total_gems FROM user_achievements WHERE userId = :userId AND is_claimed = true";
		var gemsStats = queryExecute( gemsSql, { userId: { value: session.userId, cfsqltype: "cf_sql_varchar" } }, options );

		// Get streak info
		var streakInfo = QuizService.getUserStreak( session.userId );

		return event.renderData( type="json", data={
			"success": true,
			"stats": {
				"quizzes_taken": val( quizStats.quizzes_taken ),
				"total_correct": val( quizStats.total_correct ),
				"total_questions": val( quizStats.total_questions ),
				"total_xp": val( quizStats.total_xp ),
				"total_gems": val( gemsStats.total_gems ),
				"current_streak": val( streakInfo.currentStreak )
			}
		} );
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
