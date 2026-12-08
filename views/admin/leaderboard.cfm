<cfoutput>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Admin Leaderboard</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.7/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-LN+7fdVzj6u52u30Kp6M/trliBMCMKTyK833zpbD+pXdCLuTusPj697FH4R/5mcr" crossorigin="anonymous">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.8.1/font/bootstrap-icons.css">
</head>
<body class="p-4">

<div class="container">
    <h2>Admin Leaderboard</h2>

    <div class="card border-0 shadow-sm mb-4">
        <div class="card-body py-3">
            <p class="small text-muted">
                View the leaderboard sorted by <strong>XP Points</strong> or <strong>Day Streak</strong> to differentiate users based on quiz points vs login streak points.
            </p>
        </div>
    </div>

    <div class="row mb-3">
        <div class="col-md-6">
            <label class="form-label small">Sort by:</label>
            <select class="form-select form-select-sm" id="sortBy">
                <option value="xp" #prc.sortBy EQ 'xp' ? 'selected' : ''#">XP Points (total_xp)</option>
                <option value="streak" #prc.sortBy EQ 'streak' ? 'selected' : ''#">Day Streak (current_streak)</option>
            </select>
        </div>
        <div class="col-md-3">
            <label class="form-label small">Limit:</label>
            <select class="form-select form-select-sm" id="limit">
                <option value="10">10</option>
                <option value="25">25</option>
                <option value="50">50</option>
                <option value="100">100</option>
            </select>
        </div>
    </div>

    <div class="table-responsive">
        <table class="table table-hover align-middle mb-0">
            <thead class="table-light">
                <tr class="text-uppercase small text-muted">
                    <th>Rank</th>
                    <th>Learner</th>
                    <th class="text-center">Quizzes</th>
                    <th class="text-center">Accuracy</th>
                    <th class="text-center">Day Streak</th>
                    <th class="text-end">Quiz XP</th>
                    <th class="text-end">Streak XP</th>
                    <th class="text-end">Total XP</th>
                </tr>
            </thead>
            <tbody id="leaderboardTable">
                <cfif structKeyExists(session, "user") AND session.user EQ "admin">
                    <cfif prc.sortBy EQ "streak">
                        <cfset adminLeaders = QuizService.getLeaderboard( limit = 100 ) />
                        <cfloop query="#adminLeaders">
                            <cfset rowIdx = 0 />
                            <cfset displayRank = 0 />
                            <cfset prevXp = -1 />
                            <cfset prevStreak = -1 />
                            <cfset rowIdx++ />
                            <cfif val( leaders.total_xp ) NEQ prevXp OR val( leaders.current_streak ) NEQ prevStreak>
                                <cfset displayRank = rowIdx />
                                <cfset prevXp = val( leaders.total_xp ) />
                                <cfset prevStreak = val( leaders.current_streak ) />
                            </cfif>
                            <cfset acc = leaders.total_questions GT 0 ? round( (leaders.total_correct / leaders.total_questions) * 100 ) : 0 />
                            <tr>
                                <td class="fw-bold">
                                    <cfif displayRank EQ 1>
                                        <span class="badge bg-warning text-dark px-2 py-1"><i class="bi bi-trophy-fill me-1"></i>##1</span>
                                    <cfelseif displayRank EQ 2>
                                        <span class="badge bg-secondary px-2 py-1">##2</span>
                                    <cfelseif displayRank EQ 3>
                                        <span class="badge bg-info text-dark px-2 py-1">##3</span>
                                    <cfelse>
                                        <span class="text-muted">###displayRank#</span>
                                    </cfif>
                                </td>
                                <td class="fw-semibold">
                                    <i class="bi bi-person-circle me-2 text-primary"></i>#encodeForHTML(leaders.username)#
                                </td>
                                <td class="text-center">#leaders.quizzes_taken#</td>
                                <td class="text-center">
                                    <span class="badge bg-success-subtle text-success border">#acc#% (#leaders.total_correct#/#leaders.total_questions#)</span>
                                </td>
                                <td class="text-center text-nowrap">
                                    <span class="badge bg-light text-dark border">
                                        <i class="bi bi-fire text-danger me-1"></i>#val(leaders.current_streak)#d (#val(leaders.streak_points)# pts)
                                    </span>
                                </td>
                                <td class="text-end text-muted small text-nowrap">#val(leaders.quiz_xp)#</td>
                                <td class="text-end text-muted small text-nowrap">#val(leaders.streak_xp)#</td>
                                <td class="text-end pe-3 pe-md-4 fw-bold text-primary text-nowrap">
                                    <i class="bi bi-lightning-charge-fill text-warning me-1"></i>#val(leaders.total_xp)# XP
                                </td>
                            </tr>
                        </cfloop>
                        <cfelse>
                            <cfset adminLeaders = QuizService.getLeaderboard( limit = prc.limit ) />
                            <cfloop query="#adminLeaders">
                                <cfset rowIdx = 0 />
                                <cfset displayRank = 0 />
                                <cfset prevXp = -1 />
                                <cfloop query="#adminLeaders">
                                    <cfset rowIdx++ />
                                    <cfif val( leaders.total_xp ) NEQ prevXp>
                                        <cfset displayRank = rowIdx />
                                        <cfset prevXp = val( leaders.total_xp ) />
                                    </cfif>
                                    <cfset acc = leaders.total_questions GT 0 ? round( (leaders.total_correct / leaders.total_questions) * 100 ) : 0 />
                                    <tr>
                                        <td class="fw-bold">
                                            <cfif displayRank EQ 1>
                                                <span class="badge bg-warning text-dark px-2 py-1"><i class="bi bi-trophy-fill me-1"></i>##1</span>
                                            <cfelseif displayRank EQ 2>
                                                <span class="badge bg-secondary px-2 py-1">##2</span>
                                            <cfelseif displayRank EQ 3>
                                                <span class="badge bg-info text-dark px-2 py-1">##3</span>
                                            <cfelse>
                                                <span class="text-muted">###displayRank#</span>
                                            </cfif>
                                        </td>
                                        <td class="fw-semibold">
                                            <i class="bi bi-person-circle me-2 text-primary"></i>#encodeForHTML(leaders.username)#
                                        </td>
                                        <td class="text-center">#leaders.quizzes_taken#</td>
                                        <td class="text-center">
                                            <span class="badge bg-success-subtle text-success border">#acc#% (#leaders.total_correct#/#leaders.total_questions#)</span>
                                        </td>
                                        <td class="text-center text-nowrap">
                                            <span class="badge bg-light text-dark border">
                                                <i class="bi bi-fire text-danger me-1"></i>#val(leaders.current_streak)#d (#val(leaders.streak_points)# pts)
                                            </span>
                                        </td>
                                        <td class="text-end text-muted small text-nowrap">#val(leaders.quiz_xp)#</td>
                                        <td class="text-end text-muted small text-nowrap">#val(leaders.streak_xp)#</td>
                                        <td class="text-end pe-3 pe-md-4 fw-bold text-primary text-nowrap">
                                            <i class="bi bi-lightning-charge-fill text-warning me-1"></i>#val(leaders.total_xp)# XP
                                        </td>
                                    </tr>
                                </cfloop>
                            </cfif>
                        </tbody>
                    </table>
                <cfelse>
                    <tr>
                        <td colspan="8" class="text-center text-danger">
                            <strong>Access Denied</strong> - Admin privileges required.
                        </td>
                    </tr>
                </cfif>
            </tbody>
        </table>
    </div>

    <hr class="my-4">
    <p class="small text-muted">
        Leaderboard sorted by: <strong id="sortByLabel">#prc.sortLabel#</strong> |
        Data based on all users in the system. Refresh to apply new sort criteria.
    </p>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.7/dist/js/bootstrap.bundle.min.js" integrity="sha384-ndDqU0Gzau9qJ1lfW4pNLlhNTkCfHzAVBReH9diLvGRem5+R9g2FzA8ZGN954O5Q" crossorigin="anonymous"></script>
<script>
document.addEventListener('DOMContentLoaded', function() {
    const sortBy = document.getElementById('sortBy');
    const sortByLabel = document.getElementById('sortByLabel');

    sortBy.addEventListener('change', function() {
        sortByLabel.textContent = this.options[this.selectedIndex].text;
        // Reload leaderboard with new sort criteria
        location.reload();
    });
});
</script>

</body>
</html>
</cfoutput>