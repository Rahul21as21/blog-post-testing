<cfoutput>
    <cfset drafts = prc.drafts />

    <div class="draft_list container-fluid px-3 px-md-4 pb-5">
        <div class="bg-primary text-white rounded p-3 mb-4 shadow-sm d-flex flex-wrap align-items-center justify-content-between gap-2">
            <div class="d-flex align-items-center gap-2">
                <i class="bi bi-file-earmark-text fs-4"></i>
                <h1 class="h4 mb-0">Draft Posts</h1>
            </div>
            <div class="d-flex align-items-center gap-2">
                <span class="badge bg-light text-primary fw-semibold">#drafts.recordCount# #drafts.recordCount EQ 1 ? 'Draft' : 'Drafts'#</span>
                <a href="#event.buildLink('post.addedit_post')#" class="btn btn-sm btn-light text-primary fw-semibold">
                    <i class="bi bi-plus-circle me-1"></i>New Post / Draft
                </a>
            </div>
        </div>

        <cfif prc.keyExists("search") AND len(prc.search)>
            <div class="d-flex align-items-center justify-content-between alert alert-info shadow-sm border-0 mb-4">
                <span><i class="bi bi-search me-2"></i>Showing draft results for: <strong>#encodeForHTML(prc.search)#</strong></span>
                <a href="#event.buildLink('post.draft_list')#" class="btn btn-sm btn-outline-secondary">Clear</a>
            </div>
        </cfif>

        <div class="card border-0 shadow-sm">
            <div class="card-header bg-white fw-semibold py-3 d-flex align-items-center justify-content-between">
                <span><i class="bi bi-hourglass-split me-2 text-primary"></i>Pending Drafts</span>
                <span class="text-muted small fw-normal">Review a draft, publish it live, or reject/delete it</span>
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr class="text-uppercase small text-muted">
                                <th class="ps-3 ps-md-4">Title</th>
                                <th class="text-nowrap" style="width: 150px;">Author</th>
                                <th class="text-nowrap" style="width: 175px;">Created</th>
                                <th class="text-end pe-3 pe-md-4 text-nowrap" style="width: 280px;">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <cfif drafts.recordCount>
                                <cfloop query="#drafts#">
                                    <tr>
                                        <td class="ps-3 ps-md-4">
                                            <a href="#event.buildLink('post.addedit_post?id=#drafts.id#&edit')#" class="fw-semibold text-dark text-decoration-none">
                                                #encodeForHTML(drafts.post_title)#
                                            </a>
                                            <cfif structKeyExists(drafts, "short_summary") AND len(trim(drafts.short_summary))>
                                                <div class="text-muted small text-truncate" style="max-width: 380px;">#encodeForHTML(drafts.short_summary)#</div>
                                            </cfif>
                                        </td>
                                        <td class="text-muted small text-nowrap">
                                            <cfif structKeyExists(drafts, "author_name") AND len(trim(drafts.author_name))>
                                                <i class="bi bi-person me-1"></i>#encodeForHTML(drafts.author_name)#
                                            <cfelse>
                                                &mdash;
                                            </cfif>
                                        </td>
                                        <td class="text-muted small text-nowrap">
                                            <cfif isDate(drafts.createdAt)>
                                                <span class="d-inline-flex align-items-center gap-1">
                                                    <i class="fa-solid fa-calendar-days small"></i>#DateFormat(drafts.createdAt, "mmmm-dd-yyyy")#
                                                </span>
                                            </cfif>
                                        </td>
                                        <td class="text-end pe-3 pe-md-4 text-nowrap">
                                            <div class="d-inline-flex flex-nowrap align-items-center justify-content-end gap-2">
                                                <a href="#event.buildLink('post.addedit_post?id=#drafts.id#&edit')#" class="btn btn-sm btn-outline-primary fw-semibold text-nowrap">
                                                    <i class="bi bi-pencil-square me-1"></i>Review
                                                </a>
                                                <a href="#event.buildLink('post.draft_list?id=#drafts.id#&publish')#" class="btn btn-sm btn-success fw-semibold text-nowrap">
                                                    <i class="bi bi-send-check me-1"></i>Publish
                                                </a>
                                                <a href="#event.buildLink('post.draft_list?id=#drafts.id#&reject')#"
                                                   data-swal-confirm="Are you sure you want to permanently reject and delete this draft?"
                                                   class="btn btn-sm btn-outline-danger fw-semibold text-nowrap">
                                                    <i class="bi bi-trash me-1"></i>Reject
                                                </a>
                                            </div>
                                        </td>
                                    </tr>
                                </cfloop>
                            <cfelse>
                                <tr>
                                    <td colspan="4" class="text-center text-muted py-5">
                                        <i class="bi bi-file-earmark-check fs-2 d-block mb-2"></i>
                                        No saved drafts found.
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
