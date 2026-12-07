<cfoutput>
    <cfset listing_blogpost = prc.listing_blogpost />
    <cfset count = prc.countofcomments />

    <div class="post_list container-fluid px-3 px-md-4 pb-5">
        <div class="bg-primary text-white rounded p-3 mb-4 shadow-sm d-flex flex-wrap align-items-center justify-content-between gap-2">
            <div class="d-flex align-items-center gap-2">
                <i class="bi bi-journal-richtext fs-4"></i>
                <h1 class="h4 mb-0">All Posts</h1>
            </div>
            <div class="d-flex align-items-center gap-2">
                <span class="badge bg-light text-primary fw-semibold">#listing_blogpost.recordCount# #listing_blogpost.recordCount EQ 1 ? 'Post' : 'Posts'#</span>
                <a href="#event.buildLink('post.addedit_post')#" class="btn btn-sm btn-light text-primary fw-semibold">
                    <i class="bi bi-plus-circle me-1"></i>Add Post
                </a>
            </div>
        </div>

        <cfif prc.keyExists("search") AND len(prc.search)>
            <div class="d-flex align-items-center justify-content-between alert alert-info shadow-sm border-0 mb-4">
                <span><i class="bi bi-search me-2"></i>Showing search results for: <strong>#encodeForHTML(prc.search)#</strong></span>
                <a href="#event.buildLink('post.post_list')#" class="btn btn-sm btn-outline-secondary">Clear</a>
            </div>
        </cfif>

        <div class="card border-0 shadow-sm">
            <div class="card-header bg-white fw-semibold py-3 d-flex align-items-center justify-content-between">
                <span><i class="bi bi-list-ul me-2 text-primary"></i>Manage Blog Posts</span>
                <span class="text-muted small fw-normal">Click a title or Edit to update a post</span>
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr class="text-uppercase small text-muted">
                                <th class="ps-3 ps-md-4">Title</th>
                                <th class="text-nowrap" style="width: 150px;">Author</th>
                                <th class="text-nowrap" style="width: 175px;">Date</th>
                                <th class="text-center text-nowrap" style="width: 120px;">Comments</th>
                                <th class="text-end pe-3 pe-md-4 text-nowrap" style="width: 190px;">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <cfif listing_blogpost.recordCount>
                                <cfloop query="#listing_blogpost#">
                                    <tr>
                                        <td class="ps-3 ps-md-4">
                                            <a href="#event.buildLink('post.addedit_post?id=#listing_blogpost.id#&edit')#" class="fw-semibold text-dark text-decoration-none">
                                                #encodeForHTML(listing_blogpost.post_title)#
                                            </a>
                                        </td>
                                        <td class="text-muted small text-nowrap">
                                            <cfif structKeyExists(listing_blogpost, "author_name") AND len(trim(listing_blogpost.author_name))>
                                                <i class="bi bi-person me-1"></i>#encodeForHTML(listing_blogpost.author_name)#
                                            <cfelse>
                                                &mdash;
                                            </cfif>
                                        </td>
                                        <td class="text-muted small text-nowrap">
                                            <cfif isDate(listing_blogpost.createdAt)>
                                                <cfset date = DateFormat(listing_blogpost.createdAt, "mmmm-dd-yyyy") />
                                                <span class="d-inline-flex align-items-center gap-1">
                                                    <i class="fa-solid fa-calendar-days small"></i>#date#
                                                </span>
                                            </cfif>
                                        </td>
                                        <td class="text-center">
                                            <a href="#event.buildLink("main.blogdetails?postid=#listing_blogpost.id###comments-section")#" class="badge rounded-pill bg-primary-subtle text-primary border text-decoration-none px-3 py-2">
                                                <i class="bi bi-chat-dots me-1"></i>#listing_blogpost.count#
                                            </a>
                                        </td>
                                        <td class="text-end pe-3 pe-md-4 text-nowrap">
                                            <div class="d-inline-flex flex-nowrap align-items-center justify-content-end gap-2">
                                                <a href="#event.buildLink('post.addedit_post?id=#listing_blogpost.id#&edit')#" class="btn btn-sm btn-outline-primary fw-semibold d-inline-flex align-items-center text-nowrap">
                                                    <img src="assets/images/image2.jpg" width="18" height="18" class="me-1 rounded-1" alt="">Edit
                                                </a>
                                                <a href="#event.buildLink('post.post_list?id=#listing_blogpost.id#&delete')#"
                                                   data-swal-confirm="Are you sure you want to delete this post?"
                                                   class="btn btn-sm btn-outline-danger fw-semibold d-inline-flex align-items-center text-nowrap">
                                                    <img src="assets/images/image3.jpg" width="18" height="18" class="me-1 rounded-1" alt="">Delete
                                                </a>
                                            </div>
                                        </td>
                                    </tr>
                                </cfloop>
                            <cfelse>
                                <tr>
                                    <td colspan="5" class="text-center text-muted py-5">
                                        <i class="bi bi-inbox fs-2 d-block mb-2"></i>
                                        No posts found.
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
