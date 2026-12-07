<cfoutput>
    <div class="container mt-5">
        <div class="d-flex align-items-center justify-content-between mt-3 mb-3">
            <div class="d-flex align-items-center">
                <i class="bi bi-clock-history text-success me-2 fs-4"></i>
                <h1 class="h4 mb-0">Latest Posts</h1>
            </div>
            <a href="#event.buildLink('main.home')#" class="btn btn-sm btn-outline-primary">
                <i class="bi bi-arrow-left me-1"></i>All Blogs
            </a>
        </div>

        #renderView( view="main/_curated_tabs" )#
        #renderView( view="main/_post_cards" )#
    </div>
</cfoutput>
