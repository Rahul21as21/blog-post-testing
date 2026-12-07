<cfoutput>
    <cfset total = prc.totalblog_list />
    <div class="container-fluid px-3 px-md-4 pt-3">
        <div class="overview">
            <h1 class="h4 text-white mb-0">Overview</h1>
        </div>
        <div class="row g-4 mt-1 mb-5 align-items-stretch">
            <div class="col-12 col-xl-5">
                <div class="sitestats h-100 mt-0 mw-100">
                    <div class="statshead px-3 py-2">
                        <h5 class="text-white mb-0">Your Site Statistics</h5>
                    </div>
                    <div class="p-3 p-md-4">
                <p class="fw-bold">This blog has:</p>
                <ul>
                    <li>#total.postcount# published posts,</li>
                    <li>#total.commentcount# comments</li>
                </ul>
                <cfif isDate(total.first_date)>
                    <cfset startDate = createDate(year(total.first_date), month(total.first_date), day(total.first_date)) />
                    <cfset endDate = createDate(year(now()), month(now()), day(now())) />
                    <cfset years = dateDiff("yyyy", startDate, endDate) />
                    <cfset cursorDate = dateAdd("yyyy", years, startDate) />
                    <cfif cursorDate GT endDate>
                        <cfset years = years - 1 />
                        <cfset cursorDate = dateAdd("yyyy", years, startDate) />
                    </cfif>
                    <cfset months = dateDiff("m", cursorDate, endDate) />
                    <cfset cursorDate = dateAdd("m", months, cursorDate) />
                    <cfif cursorDate GT endDate>
                        <cfset months = months - 1 />
                        <cfset cursorDate = dateAdd("m", months, dateAdd("yyyy", years, startDate)) />
                    </cfif>
                    <cfset remainingDays = dateDiff("d", cursorDate, endDate) />
                    <cfset weeks = int(remainingDays / 7) />
                    <cfset day = remainingDays MOD 7 />

                    <cfset ageParts = [] />
                    <cfif years GT 0>
                        <cfset arrayAppend(ageParts, "#years# #years EQ 1 ? 'year' : 'years'#") />
                    </cfif>
                    <cfif months GT 0>
                        <cfset arrayAppend(ageParts, "#months# #months EQ 1 ? 'month' : 'months'#") />
                    </cfif>
                    <cfif weeks GT 0>
                        <cfset arrayAppend(ageParts, "#weeks# #weeks EQ 1 ? 'week' : 'weeks'#") />
                    </cfif>
                    <cfif day GT 0>
                        <cfset arrayAppend(ageParts, "#day# #day EQ 1 ? 'day' : 'days'#") />
                    </cfif>

                    <p class="mb-0">
                        <cfif arrayLen(ageParts)>
                            The First Post was created #arrayToList(ageParts, ", ")# ago
                            <span class="text-muted small">(#dateFormat(startDate, "mmmm dd, yyyy")#)</span>
                        <cfelse>
                            The First Post was created today
                        </cfif>
                    </p>
                </cfif>
            </div>
        </div>
            </div>

        <cfset recentComments = prc.keyExists("recentComments") ? prc.recentComments : queryNew("") />
            <div class="col-12 col-xl-7">
                <div class="sitestats h-100 mt-0 mw-100">
                    <div class="statshead px-3 py-2">
                        <h5 class="text-white mb-0">Recent Reader Comments</h5>
                    </div>
                    <div class="p-3 p-md-4">
                        <cfif recentComments.recordCount>
                            <div class="list-group list-group-flush">
                                <cfloop query="#recentComments#">
                                    <div class="list-group-item px-0 py-3">
                                        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-1">
                                            <strong class="text-dark">#encodeForHTML(recentComments.name)#</strong>
                                            <cfif isDate(recentComments.createdAt)>
                                                <span class="text-muted small">#DateFormat(recentComments.createdAt, "mmmm dd, yyyy")#</span>
                                            </cfif>
                                        </div>
                                        <p class="mb-1 text-body small text-break">#encodeForHTML(recentComments.description)#</p>
                                        <a href="#event.buildLink('main.blogdetails?postid=#recentComments.postId###comments-section')#" class="small text-decoration-none">
                                            On: #encodeForHTML(recentComments.post_title)# <i class="bi bi-box-arrow-up-right ms-1"></i>
                                        </a>
                                    </div>
                                </cfloop>
                            </div>
                        <cfelse>
                            <p class="text-muted mb-0">No recent comments yet.</p>
                        </cfif>
                    </div>
                </div>
            </div>
        </div>
    </div>
</cfoutput>