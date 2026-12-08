component singleton {
	property name="quizDAO" inject="DAO.quiz";

	public struct function recordUserLogin( required string userId, required string username ){
		return quizDAO.recordUserLogin( userId = arguments.userId, username = arguments.username );
	}

	public struct function getUserStreak( required string userId ){
		return quizDAO.getUserStreak( userId = arguments.userId );
	}

	public struct function getCachedQuiz( required string postId ){
		return quizDAO.getCachedQuiz( postId = arguments.postId );
	}

	public void function saveCachedQuiz( required string postId, required array questions ){
		quizDAO.saveCachedQuiz( postId = arguments.postId, questions = arguments.questions );
	}

	public query function getUserAttempt( required string postId, required string userId ){
		return quizDAO.getUserAttempt( postId = arguments.postId, userId = arguments.userId );
	}

	public boolean function saveAttempt( required string postId, required string userId, required string username, required string categoryTitle, required numeric score, required numeric totalQuestions, required numeric xpEarned ){
		return quizDAO.saveAttempt( argumentCollection = arguments );
	}

	public numeric function getUserTotalXp( required string userId ){
		return quizDAO.getUserTotalXp( userId = arguments.userId );
	}

	public query function getLeaderboard( string categoryTitle = "", numeric limit = 25 ){
		return quizDAO.getLeaderboard( argumentCollection = arguments );
	}

	public numeric function calculateStreakPoints( required numeric streakDays ){
		return quizDAO.calculateStreakPoints( streakDays = arguments.streakDays );
	}
}
