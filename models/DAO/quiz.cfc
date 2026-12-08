component singleton {
			property name="settings" inject="coldbox:setting:appSettings";
			variables.quizSchemaReady = false;

			private void function ensureSchema(){
				if( variables.quizSchemaReady ){
					return;
				}
				var options = { datasource: settings.dsn };
				queryExecute( "
						CREATE TABLE IF NOT EXISTS post_quizzes (
							id VARCHAR(36) NOT NULL PRIMARY KEY,
							postId VARCHAR(36) NOT NULL,
							questionsJson LONGTEXT NOT NULL,
							createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
							UNIQUE KEY uq_quiz_post (postId)
						)
					", {}, options );
				queryExecute( "
						CREATE TABLE IF NOT EXISTS quiz_attempts (
							id VARCHAR(36) NOT NULL PRIMARY KEY,
							postId VARCHAR(36) NOT NULL,
							userId VARCHAR(64) NOT NULL,
							username VARCHAR(100) NOT NULL,
							categoryTitle VARCHAR(100) NOT NULL DEFAULT 'General',
							score INT NOT NULL DEFAULT 0,
							totalQuestions INT NOT NULL DEFAULT 3,
							xpEarned INT NOT NULL DEFAULT 0,
							createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
							UNIQUE KEY uq_quiz_user_post (postId, userId)
						)
					", {}, options );
				queryExecute( "
						CREATE TABLE IF NOT EXISTS user_login_streaks (
							userId VARCHAR(64) NOT NULL PRIMARY KEY,
							username VARCHAR(100) NOT NULL,
							currentStreak INT NOT NULL DEFAULT 1,
							longestStreak INT NOT NULL DEFAULT 1,
							totalLoginDays INT NOT NULL DEFAULT 1,
							streakPoints INT NOT NULL DEFAULT 0,
							streakXp INT NOT NULL DEFAULT 0,
							lastLoginDate DATE NOT NULL,
							updatedAt DATETIME DEFAULT CURRENT_TIMESTAMP
						)
					", {}, options );
				queryExecute( "
						CREATE TABLE IF NOT EXISTS user_achievements (
							id VARCHAR(36) NOT NULL PRIMARY KEY,
							userId VARCHAR(64) NOT NULL,
							achievement_id VARCHAR(100) NOT NULL,
							achievement_name VARCHAR(255) NOT NULL,
							achievement_description TEXT,
							target_value INT NOT NULL,
							current_progress INT NOT NULL DEFAULT 0,
							gem_reward INT NOT NULL,
							is_claimed BOOLEAN NOT NULL DEFAULT FALSE,
							created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
							claimed_at DATETIME NULL,
							UNIQUE KEY uq_user_achievement (userId, achievement_id)
						)
					", {}, options );
				variables.quizSchemaReady = true;
			}

			public numeric function calculateStreakPoints( required numeric streakDays ){
				var d = int( arguments.streakDays );
				if( d >= 500 ) return 250;
				if( d >= 400 ) return 165;
				if( d >= 300 ) return 145;
				if( d >= 200 ) return 125;
				if( d >= 150 ) return 110;
				if( d >= 100 ) return 90;
				if( d >= 85 )  return 70;
				if( d >= 60 )  return 45;
				if( d >= 45 )  return 30;
				if( d >= 30 )  return 18;
				if( d >= 20 )  return 10;
				if( d >= 15 )  return 6;
				if( d >= 10 )  return 3;
				if( d >= 3 )   return 1;
				return 0;
			}

			public struct function recordUserLogin( required string userId, required string username ){
				ensureSchema();
				var options = { datasource: settings.dsn };
				var uid = trim( arguments.userId );
				var uname = left( trim( arguments.username ), 100 );
				var todayStr = dateFormat( now(), "yyyy-mm-dd" );

				var existing = queryExecute(
					"SELECT * FROM user_login_streaks WHERE userId = :userId LIMIT 1",
					{ userId: { value: uid, cfsqltype: "cf_sql_varchar", maxlength: "64" } },
					options
				);

				var currentStreak = 1;
				var longestStreak = 1;
				var totalDays = 1;

				if( existing.recordCount ){
					var lastStr = dateFormat( existing.lastLoginDate, "yyyy-mm-dd" );
					currentStreak = val( existing.currentStreak );
					longestStreak = val( existing.longestStreak );
					totalDays = val( existing.totalLoginDays );

					if( lastStr NEQ todayStr ){
						var dayDiff = dateDiff( "d", parseDateTime( lastStr ), parseDateTime( todayStr ) );
						if( dayDiff == 1 ){
							currentStreak++;
						} else if( dayDiff > 1 ){
							currentStreak = 1;
						}
						totalDays++;
						if( currentStreak > longestStreak ){
							longestStreak = currentStreak;
						}
					}
				}

				var sPoints = existing.recordCount ? val( existing.streakPoints ) : 0;
				var sXp = existing.recordCount ? val( existing.streakXp ) : 0;

				if( existing.recordCount ){
					queryExecute(
						"UPDATE user_login_streaks
						 SET username = :username, currentStreak = :currentStreak, longestStreak = :longestStreak,
						     totalLoginDays = :totalLoginDays,
						     lastLoginDate = :lastLoginDate, updatedAt = NOW()
						 WHERE userId = :userId",
						{
							userId: { value: uid, cfsqltype: "cf_sql_varchar", maxlength: "64" },
							username: { value: uname, cfsqltype: "cf_sql_varchar", maxlength: "100" },
							currentStreak: { value: int( currentStreak ), cfsqltype: "cf_sql_integer" },
							longestStreak: { value: int( longestStreak ), cfsqltype: "cf_sql_integer" },
							totalLoginDays: { value: int( totalDays ), cfsqltype: "cf_sql_integer" },
							lastLoginDate: { value: todayStr, cfsqltype: "cf_sql_date" }
						},
						options
					);
				} else {
					queryExecute(
						"INSERT INTO user_login_streaks (userId, username, currentStreak, longestStreak, totalLoginDays, streakPoints, streakXp, lastLoginDate)
						 VALUES (:userId, :username, :currentStreak, :longestStreak, :totalLoginDays, 0, 0, :lastLoginDate)",
						{
							userId: { value: uid, cfsqltype: "cf_sql_varchar", maxlength: "64" },
							username: { value: uname, cfsqltype: "cf_sql_varchar", maxlength: "100" },
							currentStreak: { value: int( currentStreak ), cfsqltype: "cf_sql_integer" },
							longestStreak: { value: int( longestStreak ), cfsqltype: "cf_sql_integer" },
							totalDays: { value: int( totalDays ), cfsqltype: "cf_sql_integer" },
							lastLoginDate: { value: todayStr, cfsqltype: "cf_sql_date" }
						},
						options
					);
				}

				return {
					"currentStreak": currentStreak,
					"longestStreak": longestStreak,
					"totalLoginDays": totalDays,
					"streakPoints": sPoints,
					"streakXp": sXp
				};
			}

			public struct function getUserStreak( required string userId ){
				ensureSchema();
				var options = { datasource: settings.dsn };
				var q = queryExecute(
					"SELECT uls.currentStreak, uls.longestStreak, uls.totalLoginDays,
					        COALESCE((SELECT SUM(ua.gem_reward) FROM user_achievements ua WHERE ua.userId = uls.userId AND ua.is_claimed = 1), 0) AS streakPoints
					 FROM user_login_streaks uls WHERE uls.userId = :userId LIMIT 1",
					{ userId: { value: trim( arguments.userId ), cfsqltype: "cf_sql_varchar", maxlength: "64" } },
					options
				);
				if( q.recordCount ){
					var claimedPts = val( q.streakPoints );
					return {
						"currentStreak": val( q.currentStreak ),
						"longestStreak": val( q.longestStreak ),
						"totalLoginDays": val( q.totalLoginDays ),
						"streakPoints": claimedPts,
						"streakXp": claimedPts * 2
					};
				}
				return { "currentStreak": 0, "longestStreak": 0, "totalLoginDays": 0, "streakPoints": 0, "streakXp": 0 };
			}

			public struct function getCachedQuiz( required string postId ){
				ensureSchema();
				var options = { datasource: settings.dsn };
				var q = queryExecute(
					"SELECT questionsJson FROM post_quizzes WHERE postId = :postId LIMIT 1",
					{ postId: { value: trim( arguments.postId ), cfsqltype: "cf_sql_varchar", maxlength: "36" } },
					options
				);
				if( q.recordCount ){
					try {
						var parsed = deserializeJSON( q.questionsJson );
						if( isArray( parsed ) && arrayLen( parsed ) && isStruct( parsed[1] ) && structKeyExists( parsed[1], "difficulty" ) ){
							return { "found": true, "questions": parsed };
						}
					} catch( any e ){}
				}
				return { "found": false, "questions": [] };
			}

			public void function saveCachedQuiz( required string postId, required array questions ){
				ensureSchema();
				var options = { datasource: settings.dsn };
				var existing = queryExecute(
					"SELECT id FROM post_quizzes WHERE postId = :postId LIMIT 1",
					{ postId: { value: trim( arguments.postId ), cfsqltype: "cf_sql_varchar", maxlength: "36" } },
					options
				);
				if( existing.recordCount ){
					queryExecute(
						"UPDATE post_quizzes SET questionsJson = :questionsJson, createdAt = NOW() WHERE postId = :postId",
						{
							postId: { value: trim( arguments.postId ), cfsqltype: "cf_sql_varchar", maxlength: "36" },
							questionsJson: { value: serializeJSON( arguments.questions ), cfsqltype: "cf_sql_longvarchar" }
						},
						options
					);
					return;
				}
				queryExecute(
					"INSERT INTO post_quizzes (id, postId, questionsJson) VALUES (:id, :postId, :questionsJson)",
					{
						id: { value: createUUID(), cfsqltype: "cf_sql_varchar", maxlength: "36" },
						postId: { value: trim( arguments.postId ), cfsqltype: "cf_sql_varchar", maxlength: "36" },
						questionsJson: { value: serializeJSON( arguments.questions ), cfsqltype: "cf_sql_longvarchar" }
					},
					options
				);
			}

			public query function getUserAttempt( required string postId, required string userId ){
				ensureSchema();
				var options = { datasource: settings.dsn };
				return queryExecute(
					"SELECT score, totalQuestions, xpEarned, createdAt FROM quiz_attempts WHERE postId = :postId AND userId = :userId LIMIT 1",
					{
						postId: { value: trim( arguments.postId ), cfsqltype: "cf_sql_varchar", maxlength: "36" },
						userId: { value: trim( arguments.userId ), cfsqltype: "cf_sql_varchar", maxlength: "64" }
					},
					options
				);
			}

			public boolean function saveAttempt( required string postId, required string userId, required string username, required string categoryTitle, required numeric score, required numeric totalQuestions, required numeric xpEarned ){
				ensureSchema();
				var existing = getUserAttempt( arguments.postId, arguments.userId );
				if( existing.recordCount ){
					return false;
				}
				var options = { datasource: settings.dsn };
				queryExecute(
					"INSERT INTO quiz_attempts (id, postId, userId, username, categoryTitle, score, totalQuestions, xpEarned)
						 VALUES (:id, :postId, :userId, :username, :categoryTitle, :score, :totalQuestions, :xpEarned)",
					{
						id: { value: createUUID(), cfsqltype: "cf_sql_varchar", maxlength: "36" },
						postId: { value: trim( arguments.postId ), cfsqltype: "cf_sql_varchar", maxlength: "36" },
						userId: { value: trim( arguments.userId ), cfsqltype: "cf_sql_varchar", maxlength: "64" },
						username: { value: left( trim( arguments.username ), 100 ), cfsqltype: "cf_sql_varchar", maxlength: "100" },
						categoryTitle: { value: left( len( trim( arguments.categoryTitle ) ) ? trim( arguments.categoryTitle ) : "General", 100 ), cfsqltype: "cf_sql_varchar", maxlength: "100" },
						score: { value: int( arguments.score ), cfsqltype: "cf_sql_integer" },
						totalQuestions: { value: int( arguments.totalQuestions ), cfsqltype: "cf_sql_integer" },
						xpEarned: { value: int( arguments.xpEarned ), cfsqltype: "cf_sql_integer" }
					},
					options
				);
				return true;
			}

			public numeric function getUserTotalXp( required string userId ){
				ensureSchema();
				var options = { datasource: settings.dsn };
				var q = queryExecute(
					"SELECT COALESCE(SUM(xpEarned), 0) AS quizXp FROM quiz_attempts WHERE userId = :userId",
					{ userId: { value: trim( arguments.userId ), cfsqltype: "cf_sql_varchar", maxlength: "64" } },
					options
				);
				var quizXp = q.recordCount ? val( q.quizXp ) : 0;
				var streakInfo = getUserStreak( arguments.userId );
				return quizXp + streakInfo.streakXp;
			}

			public query function getLeaderboard( string categoryTitle = "", numeric limit = 25 ){
				ensureSchema();
				var options = { datasource: settings.dsn };
				var params = {
					rowLimit: { value: int( arguments.limit ), cfsqltype: "cf_sql_integer" }
				};
				var sql = "
						SELECT
							qa.userId,
							qa.username,
							COALESCE(u.nickname, '') AS nickname,
							COALESCE(u.profile_photo, '') AS profilePhoto,
							COUNT(*) AS quizzes_taken,
							SUM(qa.score) AS total_correct,
							SUM(qa.totalQuestions) AS total_questions,
							SUM(qa.xpEarned) AS quiz_xp,
							COALESCE(MAX(uls.currentStreak), 0) AS current_streak,
							COALESCE((SELECT SUM(ua.gem_reward) FROM user_achievements ua WHERE ua.userId = qa.userId AND ua.is_claimed = 1), 0) AS streak_points,
							(COALESCE((SELECT SUM(ua.gem_reward) FROM user_achievements ua WHERE ua.userId = qa.userId AND ua.is_claimed = 1), 0) * 2) AS streak_xp,
							(SUM(qa.xpEarned) + (COALESCE((SELECT SUM(ua.gem_reward) FROM user_achievements ua WHERE ua.userId = qa.userId AND ua.is_claimed = 1), 0) * 2)) AS total_xp
						FROM quiz_attempts qa
						LEFT JOIN user_login_streaks uls ON uls.userId = qa.userId
						LEFT JOIN users u ON u.id = qa.userId
						WHERE 1=1
					";
				if( len( trim( arguments.categoryTitle ) ) ){
					sql &= " AND qa.categoryTitle = :categoryTitle ";
					params.categoryTitle = { value: trim( arguments.categoryTitle ), cfsqltype: "cf_sql_varchar", maxlength: "100" };
				}
				sql &= "
						GROUP BY qa.userId, qa.username, u.nickname, u.profile_photo
						ORDER BY total_xp DESC, current_streak DESC, total_correct DESC, quizzes_taken ASC
						LIMIT :rowLimit
					";
				return queryExecute( sql, params, options );
			}
	}