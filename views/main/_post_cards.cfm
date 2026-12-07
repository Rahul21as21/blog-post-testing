<cfoutput>
    <cfset cardPosts = prc.keyExists("cardPosts") ? prc.cardPosts : queryNew("") />
    <cfset emptyMessage = prc.keyExists("emptyMessage") ? prc.emptyMessage : "No posts found." />

    <cfif cardPosts.recordCount>
        <div class="d-flex flex-column gap-4 mb-5">
            <cfloop query="#cardPosts#">
                <div class="home p-3 p-md-4 rounded border bg-white shadow-sm">
                    <div class="d-flex flex-column flex-md-row gap-3 align-items-start">
                        <cfif structKeyExists(cardPosts, "image_path") AND len(trim(cardPosts.image_path))>
                            <a href="#event.buildLink('main.blogdetails?postid=#cardPosts.id#')#" class="flex-shrink-0">
                                <img src="#encodeForHTMLAttribute(cardPosts.image_path)#" alt="#encodeForHTMLAttribute(cardPosts.post_title)#" class="rounded shadow-sm" style="width: 180px; height: 120px; object-fit: cover;">
                            </a>
                        </cfif>
                        <div class="flex-grow-1">
                            <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-2">
                                <a href="#event.buildLink('main.blogdetails?postid=#cardPosts.id#')#" class="text-decoration-none">
                                    <h4 class="mb-0">#encodeForHTML(cardPosts.post_title)#</h4>
                                </a>
                                <span class="badge rounded-pill bg-primary">
                                    <i class="bi bi-chat-dots me-1"></i>#cardPosts.comment_count# #cardPosts.comment_count EQ 1 ? 'comment' : 'comments'#
                                </span>
                            </div>
                            <a href="#event.buildLink('main.blogdetails?postid=#cardPosts.id#')#" class="text-decoration-none text-body">
                                <cfset hasCardSummary = structKeyExists(cardPosts, "short_summary") AND len(trim(cardPosts.short_summary)) />
                                <p class="mb-0">#hasCardSummary ? encodeForHTML(cardPosts.short_summary) : cardPosts.short_description & '.....'#</p>
                            </a>
                            <cfif structKeyExists(cardPosts, "website_link") AND len(trim(cardPosts.website_link))>
                                <div class="mt-2 small">
                                    <a href="#encodeForHTMLAttribute(cardPosts.website_link)#" target="_blank" rel="noopener noreferrer" class="text-decoration-none">
                                        <i class="bi bi-link-45deg me-1"></i>#encodeForHTML(cardPosts.website_link)#
                                    </a>
                                </div>
                            </cfif>
                        </div>
                    </div>
                    <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mt-3">
                        <div class="d-flex flex-wrap align-items-center gap-2">
                            <cfloop list="#cardPosts.category#" delimiters="," item="item">
                                <span class="badge bg-secondary">#encodeForHTML(item)#</span>
                            </cfloop>
                        </div>
                        <div class="d-flex flex-wrap align-items-center gap-3 text-muted small">
                            <cfif structKeyExists(cardPosts, "author_name") AND len(trim(cardPosts.author_name))>
                                <span><i class="bi bi-person me-1"></i>#encodeForHTML(cardPosts.author_name)#</span>
                            </cfif>
                            <cfif isDate(cardPosts.createdAt)>
                                <span class="text-nowrap d-inline-flex align-items-center gap-1">
                                    <i class="fa-solid fa-calendar-days small"></i>#DateFormat(cardPosts.createdAt, "mmmm-dd-yyyy")#
                                </span>
                            </cfif>
                        </div>
                    </div>
                </div>
            </cfloop>
        </div>
    <cfelse>
        <div class="alert alert-warning">#encodeForHTML(emptyMessage)#</div>
    </cfif>
</cfoutput>
