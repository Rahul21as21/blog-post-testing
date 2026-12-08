<cfoutput>
    <cfset leaders = prc.leaders />
    <cfset categoryList = prc.categoryList />
    <cfset selectedCategory = prc.selectedCategory />
    <cfset userStreak = prc.currentUserStreak />

    <div class="container mt-4 mb-5 pb-4">
        <div class="bg-primary text-white rounded p-3 p-md-4 mb-4 shadow-sm d-flex flex-wrap align-items-center justify-content-between gap-2">
            <div class="d-flex align-items-center gap-2">
                <i class="bi bi-trophy-fill fs-3 text-warning"></i>
                <div>
                    <h1 class="h4 mb-0">Top Learners Leaderboard</h1>
                    <div class="small opacity-75">Total XP = Quiz XP + Login Streak XP (1 Streak Point = 2 XP)</div>
                </div>
            </div>
            <div class="d-flex flex-wrap align-items-center gap-2">
                <cfif structKeyExists(session, "user")>
                    <span class="badge bg-light text-dark fw-semibold px-3 py-2">
                        <i class="bi bi-person-circle text-primary me-1"></i>#encodeForHTML( session.keyExists("username") ? session.username : session.user )#
                        &middot; <i class="bi bi-fire text-danger mx-1"></i>#val( userStreak.currentStreak )#d streak (#val( userStreak.streakPoints )# pts / #val( userStreak.streakXp )# XP)
                    </span>
                    <span class="badge bg-warning text-dark fw-semibold px-3 py-2">
                        <i class="bi bi-lightning-charge-fill me-1"></i>Your Total XP: #prc.currentUserTotalXp#
                    </span>
                </cfif>
                <a href="#event.buildLink('main.home')#" class="btn btn-sm btn-outline-light fw-semibold">
                    <i class="bi bi-arrow-left me-1"></i>Back to Blogs
                </a>
            </div>
        </div>

        <div class="card border-0 shadow-sm mb-4">
            <div class="card-body py-3">
                <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-2">
                    <span class="fw-semibold text-muted small text-uppercase">Filter by Category:</span>
                    <div class="d-flex flex-wrap gap-2">
                        <a href="#event.buildLink('main.leaderboard')#"
                           class="btn btn-sm #!len(selectedCategory) ? 'btn-primary' : 'btn-outline-secondary'#">All Categories</a>
                        <cfloop query="#categoryList#">
                            <cfset isActiveCat = (selectedCategory EQ categoryList.category_title) />
                            <a href="#event.buildLink('main.leaderboard?category=' & urlEncodedFormat(categoryList.category_title))#"
                               class="btn btn-sm #isActiveCat ? 'btn-primary' : 'btn-outline-secondary'#">#encodeForHTML(categoryList.category_title)#</a>
                        </cfloop>
                    </div>
                </div>
                <div class="small text-muted border-top pt-2 mt-2">
                    <strong>Login Streak Milestones (1 Streak Pt = 2 XP):</strong>
                    3d &rarr; 1pt (2 XP) &middot; 10d &rarr; 3pts &middot; 15d &rarr; 6pts &middot; 20d &rarr; 10pts &middot; 30d &rarr; 18pts &middot; 45d &rarr; 30pts &middot; 60d &rarr; 45pts &middot; 85d &rarr; 70pts &middot; 100d &rarr; 90pts &middot; 150d &rarr; 110pts &middot; 200d &rarr; 125pts &middot; 300d &rarr; 145pts &middot; 400d &rarr; 165pts &middot; <strong>500d &rarr; 250pts (500 XP)</strong>
                </div>
            </div>
        </div>

        <div class="card border-0 shadow-sm">
            <div class="card-header bg-white fw-semibold py-3 d-flex align-items-center justify-content-between">
                <span>
                    <i class="bi bi-award me-2 text-primary"></i>
                    #len(selectedCategory) ? encodeForHTML(selectedCategory) & ' Champions' : 'Overall Rankings'#
                </span>
                <span class="text-muted small fw-normal">Users with identical Total XP share the same rank</span>
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr class="text-uppercase small text-muted">
                                <th class="ps-3 ps-md-4" style="width: 90px;">Rank</th>
                                <th>Learner</th>
                                <th class="text-center">Quizzes</th>
                                <th class="text-center">Accuracy</th>
                                <th class="text-center">Login Streak</th>
                                <th class="text-end">Quiz + Streak XP</th>
                                <th class="text-end pe-3 pe-md-4">Total XP</th>
                            </tr>
                        </thead>
                        <tbody>
                            <cfif leaders.recordCount>
                                <cfset rowIdx = 0 />
                                <cfset displayRank = 0 />
                                <cfset prevXp = -1 />
                                <cfloop query="#leaders#">
                                    <cfset rowIdx++ />
                                    <cfif val( leaders.total_xp ) NEQ prevXp>
                                        <cfset displayRank = rowIdx />
                                        <cfset prevXp = val( leaders.total_xp ) />
                                    </cfif>
                                    <cfset acc = leaders.total_questions GT 0 ? round( (leaders.total_correct / leaders.total_questions) * 100 ) : 0 />
                                    <tr>
                                        <td class="ps-3 ps-md-4 fw-bold">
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
                                        <td class="text-end text-muted small text-nowrap">
                                            #val(leaders.quiz_xp)# + #val(leaders.streak_xp)#
                                        </td>
                                        <td class="text-end pe-3 pe-md-4 fw-bold text-primary text-nowrap">
                                            <i class="bi bi-lightning-charge-fill text-warning me-1"></i>#val(leaders.total_xp)# XP
                                        </td>
                                    </tr>
                                </cfloop>
                            <cfelse>
                                <tr>
                                    <td colspan="7" class="text-center text-muted py-5">
                                        <i class="bi bi-controller fs-2 d-block mb-2"></i>
                                        No quiz scores recorded yet#len(selectedCategory) ? ' in ' & encodeForHTML(selectedCategory) : ''#. Open any blog post and click <strong>Test Your Knowledge</strong> to claim ##1!
                                    </td>
                                </tr>
                            </cfif>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>
</cfoutput>
