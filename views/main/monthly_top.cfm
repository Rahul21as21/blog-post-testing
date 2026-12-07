<cfoutput>
    <cfset monthOfYear = prc.keyExists("monthOfYear") ? prc.monthOfYear : queryNew("") />
    <cfset selectedMonth = prc.keyExists("selectedMonth") ? prc.selectedMonth : "" />
    <cfset selectedYear = prc.keyExists("selectedYear") ? prc.selectedYear : "" />

    <div class="container mt-5">
        <div class="d-flex align-items-center justify-content-between mt-3 mb-3">
            <div class="d-flex align-items-center">
                <i class="bi bi-calendar-star-fill text-warning me-2 fs-4"></i>
                <h1 class="h4 mb-0">Monthly Top Posts</h1>
            </div>
            <a href="#event.buildLink('main.home')#" class="btn btn-sm btn-outline-primary">
                <i class="bi bi-arrow-left me-1"></i>All Blogs
            </a>
        </div>

        #renderView( view="main/_curated_tabs" )#

        <cfif monthOfYear.recordCount>
            <div class="d-flex flex-wrap gap-2 mb-4">
                <a href="#event.buildLink('main.monthly_top')#" class="btn btn-sm #!len(selectedMonth) ? 'btn-dark' : 'btn-outline-secondary'#">All Months</a>
                <cfloop query="#monthOfYear#">
                    <cfif isNumeric(monthOfYear.month) AND isNumeric(monthOfYear.year)>
                        <cfset particular_month = monthAsString(monthOfYear.month, "mmm") />
                        <cfset isSelected = (selectedMonth EQ monthOfYear.month AND selectedYear EQ monthOfYear.year) />
                        <a href="#event.buildLink('main.monthly_top?month=#monthOfYear.month#&year=#monthOfYear.year#')#" class="btn btn-sm #isSelected ? 'btn-dark' : 'btn-outline-secondary'#">
                            #particular_month# #monthOfYear.year#
                        </a>
                    </cfif>
                </cfloop>
            </div>
        </cfif>

        #renderView( view="main/_post_cards" )#
    </div>
</cfoutput>
