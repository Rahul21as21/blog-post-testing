<cfoutput>
    <cfset currentAction = lCase( listLast( event.getCurrentEvent(), "." ) ) />
    <div class="d-flex flex-wrap gap-2 mb-4">
        <a href="#event.buildLink('main.popular')#" class="btn btn-sm #currentAction EQ 'popular' ? 'btn-primary' : 'btn-outline-primary'#">
            <i class="fa-solid fa-fire me-1"></i>Popular
        </a>
        <a href="#event.buildLink('main.popular_category')#" class="btn btn-sm #currentAction EQ 'popular_category' ? 'btn-primary' : 'btn-outline-primary'#">
            <i class="bi bi-tags me-1"></i>Popular by Category
        </a>
        <a href="#event.buildLink('main.monthly_top')#" class="btn btn-sm #currentAction EQ 'monthly_top' ? 'btn-primary' : 'btn-outline-primary'#">
            <i class="bi bi-calendar-star me-1"></i>Monthly Top
        </a>
        <a href="#event.buildLink('main.latest')#" class="btn btn-sm #currentAction EQ 'latest' ? 'btn-primary' : 'btn-outline-primary'#">
            <i class="bi bi-clock-history me-1"></i>Latest
        </a>
    </div>
</cfoutput>
