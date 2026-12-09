<cfoutput>
    <!--- conflict testing --->
    <cfset test = 'test' />
    <!--- conflict testing --->

    <cfset postList = prc.postList />
    <!--- <cfdump var="#postList#"/><cfabort> --->
    <cfset categoryList = prc.categoryList />
    <!--- <cfdump var="#categoryList#" /><cfabort> --->
    <!--- <cfdump var="#categoryList#" /><cfabort> --->
    <cfset monthOfYear = prc.monthOfYear />
    <!--- <cfdump var="#monthOfYear#" /><cfabort> --->

    <div class="container mt-5">
        <div class="d-flex mt-3 mb-5">
            <span>
                <i class="fa-duotone fa-solid fa-house-chimney me-2"></i>
            </span>
            <h1 class="h4 mb-0">Blog Page</h1>
        </div>
        <div class="row">
            <div class="col-12 col-lg-9">
                <cfif prc.keyExists("search") AND len(prc.search)>
                    <div class="d-flex align-items-center justify-content-between alert alert-info">
                        <span>Showing search results for: <strong>#encodeForHTML(prc.search)#</strong></span>
                        <a href="#event.buildLink('main.home')#" class="btn btn-sm btn-outline-secondary">Clear</a>
                    </div>
                </cfif>
                <div>
                    <cfif postList.recordCount>
                        <cfloop query="#postList#" startRow="#prc.startRow#" maxRows="#prc.pageSize#">
                            <div class="home mb-5">
                                <div class="d-flex flex-column flex-md-row gap-3 align-items-start">
                                    <cfif structKeyExists(postList, "image_path") AND len(trim(postList.image_path))>
                                        <a href="#event.buildLink('main.blogdetails?postid=#postList.id#')#" class="flex-shrink-0">
                                            <img src="#encodeForHTMLAttribute(postList.image_path)#" alt="#encodeForHTMLAttribute(postList.post_title)#" class="rounded shadow-sm" style="width: 180px; height: 120px; object-fit: cover;">
                                        </a>
                                    </cfif>
                                    <div class="flex-grow-1">
                                        <a href="#event.buildLink('main.blogdetails?postid=#postList.id#')#">
                                            <h4>#postList.post_title#</h4>
                                        </a>
                                        <a href="#event.buildLink('main.blogdetails?postid=#postList.id#')#">
                                            <cfset hasSummary = structKeyExists(postList, "short_summary") AND len(trim(postList.short_summary)) />
                                            <p class="mb-0">#hasSummary ? encodeForHTML(postList.short_summary) : postList.short_description & '.....'#</p>
                                        </a>
                                        <cfif structKeyExists(postList, "website_link") AND len(trim(postList.website_link))>
                                            <div class="mt-2 small">
                                                <a href="#encodeForHTMLAttribute(postList.website_link)#" target="_blank" rel="noopener noreferrer" class="text-decoration-none">
                                                    <i class="bi bi-link-45deg me-1"></i>#encodeForHTML(postList.website_link)#
                                                </a>
                                            </div>
                                        </cfif>
                                    </div>
                                </div>
                                <div class="d-flex flex-wrap gap-2 mt-3">
                                    <cfloop list="#postList.category#" delimiters="," item="item">
                                        <button class="btn btn-secondary c-title">#item#</button>
                                    </cfloop>
                                </div>
                                <div class="d-flex flex-wrap align-items-center gap-3 text-muted small mt-3">
                                    <cfif isDate(postList.createdAt)>
                                        <cfset date = DateFormat(postList.createdAt, "mmmm-dd-yyyy") />
                                        <span class="d-inline-flex align-items-center gap-1">
                                            <i class="fa-solid fa-calendar-days small"></i>#date#
                                        </span>
                                    </cfif>
                                    <cfif structKeyExists(postList, "author_name") AND len(trim(postList.author_name))>
                                        <span><i class="bi bi-person me-1"></i>#encodeForHTML(postList.author_name)#</span>
                                    </cfif>
                                </div>
                            </div>
                        </cfloop>

                        <cfif prc.totalPages GT 1>
                            <cfset queryParams = [] />
                            <cfif len(prc.titleid)><cfset arrayAppend(queryParams, "titleid=" & urlEncodedFormat(prc.titleid)) /></cfif>
                            <cfif len(prc.month) AND len(prc.year)><cfset arrayAppend(queryParams, "month=" & urlEncodedFormat(prc.month) & "&year=" & urlEncodedFormat(prc.year)) /></cfif>
                            <cfif len(prc.search)><cfset arrayAppend(queryParams, "search=" & urlEncodedFormat(prc.search)) /></cfif>
                            <cfset baseQuery = arrayLen(queryParams) ? arrayToList(queryParams, "&") & "&" : "" />
                            <nav aria-label="Blog pagination" class="d-flex justify-content-between align-items-center my-4">
                                <cfif prc.currentPage GT 1>
                                    <a href="#event.buildLink('main.home?#baseQuery#page=#prc.currentPage - 1#')#" class="btn btn-outline-primary">
                                        <i class="bi bi-arrow-left me-1"></i>Previous
                                    </a>
                                <cfelse>
                                    <span class="btn btn-outline-secondary disabled" aria-disabled="true">
                                        <i class="bi bi-arrow-left me-1"></i>Previous
                                    </span>
                                </cfif>

                                <span class="text-muted small fw-semibold">Page #prc.currentPage# of #prc.totalPages#</span>

                                <cfif prc.currentPage LT prc.totalPages>
                                    <a href="#event.buildLink('main.home?#baseQuery#page=#prc.currentPage + 1#')#" class="btn btn-outline-primary">
                                        Next<i class="bi bi-arrow-right ms-1"></i>
                                    </a>
                                <cfelse>
                                    <span class="btn btn-outline-secondary disabled" aria-disabled="true">
                                        Next<i class="bi bi-arrow-right ms-1"></i>
                                    </span>
                                </cfif>
                            </nav>
                        </cfif>
                    <cfelse>
                        <div class="alert alert-warning">No posts found.</div>
                    </cfif>
                </div>
            </div>
            <div class="col-12 col-lg-3 mt-4 mt-lg-0">
                <div class="row g-4">
                    <div class="col-12 col-md-6 col-lg-12">
                        <div class="card border-0 shadow-sm sidebar-widget overflow-hidden category-table">
                            <div class="card-header text-white py-2 px-3 d-flex align-items-center justify-content-between">
                                <h6 class="mb-0 fw-semibold d-flex align-items-center gap-2">
                                    <i class="fa-solid fa-folder-open"></i>Categories
                                </h6>
                                <cfif len(prc.titleid)>
                                    <a href="#event.buildLink('main.home')#" class="text-white small text-decoration-underline">Reset</a>
                                </cfif>
                            </div>
                            <div class="list-group list-group-flush">
                                <cfloop query="#categoryList#">
                                    <cfset isCatActive = (prc.titleid EQ categoryList.id) />
                                    <a href="#event.buildLink('main.home?titleid=#categoryList.id#')#" class="list-group-item list-group-item-action d-flex align-items-center gap-2 py-2 px-3 #isCatActive ? 'active fw-semibold' : ''#">
                                        <i class="fa-solid fa-book-open-reader small"></i>
                                        <span class="text-truncate">#encodeForHTML(categoryList.category_title)#</span>
                                    </a>
                                </cfloop>
                            </div>
                        </div>
                    </div>
                    <div class="col-12 col-md-6 col-lg-12">
                        <div class="card border-0 shadow-sm sidebar-widget overflow-hidden category-table">
                            <div class="card-header text-white py-2 px-3 d-flex align-items-center justify-content-between">
                                <h6 class="mb-0 fw-semibold d-flex align-items-center gap-2">
                                    <i class="fa-solid fa-box-archive"></i>Archives
                                </h6>
                                <cfif len(prc.month) AND len(prc.year)>
                                    <a href="#event.buildLink('main.home')#" class="text-white small text-decoration-underline">Reset</a>
                                </cfif>
                            </div>
                            <div class="list-group list-group-flush">
                                <cfloop query="#monthOfYear#">
                                    <cfif isNumeric(monthOfYear.month) AND isNumeric(monthOfYear.year)>
                                        <cfset particular_month = monthAsString(monthOfYear.month, "mmm") />
                                        <cfset isArchActive = (prc.month EQ monthOfYear.month AND prc.year EQ monthOfYear.year) />
                                        <a href="#event.buildLink('main.home?month=#monthOfYear.month#&year=#monthOfYear.year#')#" class="list-group-item list-group-item-action d-flex align-items-center gap-2 py-2 px-3 #isArchActive ? 'active fw-semibold' : ''#">
                                            <i class="fa-solid fa-calendar-days small"></i>
                                            <span>#particular_month# #monthOfYear.year#</span>
                                        </a>
                                    </cfif>
                                </cfloop>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</cfoutput>
