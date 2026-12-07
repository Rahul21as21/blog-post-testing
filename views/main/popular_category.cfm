<cfoutput>
    <cfset categoryList = prc.keyExists("categoryList") ? prc.categoryList : queryNew("") />
    <cfset selectedCategoryId = prc.keyExists("selectedCategoryId") ? prc.selectedCategoryId : "" />

    <div class="container mt-5">
        <div class="d-flex align-items-center justify-content-between mt-3 mb-3">
            <div class="d-flex align-items-center">
                <i class="bi bi-tags-fill text-primary me-2 fs-4"></i>
                <h1 class="h4 mb-0">Popular by Category</h1>
            </div>
            <a href="#event.buildLink('main.home')#" class="btn btn-sm btn-outline-primary">
                <i class="bi bi-arrow-left me-1"></i>All Blogs
            </a>
        </div>

        #renderView( view="main/_curated_tabs" )#

        <cfif categoryList.recordCount>
            <div class="d-flex flex-wrap gap-2 mb-4">
                <a href="#event.buildLink('main.popular_category')#" class="btn btn-sm #!len(selectedCategoryId) ? 'btn-dark' : 'btn-outline-secondary'#">All Categories</a>
                <cfloop query="#categoryList#">
                    <a href="#event.buildLink('main.popular_category?titleid=#categoryList.id#')#" class="btn btn-sm #selectedCategoryId EQ categoryList.id ? 'btn-dark' : 'btn-outline-secondary'#">
                        #encodeForHTML(categoryList.category_title)#
                    </a>
                </cfloop>
            </div>
        </cfif>

        #renderView( view="main/_post_cards" )#
    </div>
</cfoutput>
