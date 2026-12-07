<cfoutput>
    <cfset blog = prc.keyExists("blog") ? prc.blog : queryNew("") />
    <cfset comment = prc.keyExists("comments") ? prc.comments : queryNew("") />
    <cfif (prc.keyExists("postNotFound") AND prc.postNotFound) OR NOT blog.recordCount>
        <div class="container mt-5">
            <div class="alert alert-warning text-center p-4">
                <h4 class="mb-2">Post Not Found</h4>
                <p class="mb-3">The blog post you are looking for does not exist or has been removed.</p>
                <a href="#event.buildLink('main.home')#" class="btn btn-primary">Back to Blogs</a>
            </div>
        </div>
    <cfelse>
    <div class="container mt-5">
        <div class="row">
            <div class="col-12">
                <div>
                    <div class="home mb-5">
                        <a>
                            <h1 class="h4">#blog.post_title#</h1>
                        </a>
                        <div class="d-flex flex-wrap align-items-center gap-3 text-muted small mb-3">
                            <cfif structKeyExists(blog, "author_name") AND len(trim(blog.author_name))>
                                <span><i class="bi bi-person me-1"></i>#encodeForHTML(blog.author_name)#</span>
                            </cfif>
                            <cfif isDate(blog.createdAt)>
                                <span class="d-inline-flex align-items-center gap-1">
                                    <i class="fa-solid fa-calendar-days small"></i>#DateFormat(blog.createdAt, "mmmm-dd-yyyy")#
                                </span>
                            </cfif>
                        </div>
                        <cfif structKeyExists(blog, "short_summary") AND len(trim(blog.short_summary))>
                            <p class="text-muted border-start border-3 border-primary ps-3 mb-3">#encodeForHTML(blog.short_summary)#</p>
                        </cfif>
                        <cfif structKeyExists(blog, "image_path") AND len(trim(blog.image_path))>
                            <div class="my-3">
                                <img src="#encodeForHTMLAttribute(blog.image_path)#" alt="#encodeForHTMLAttribute(blog.post_title)#" class="img-fluid rounded shadow-sm" style="max-height: 420px; width: 100%; object-fit: cover;">
                            </div>
                        </cfif>
                        <a>
                            <p>#blog.post_description#</p>
                        </a>
                        <cfif structKeyExists(blog, "website_link") AND len(trim(blog.website_link))>
                            <p class="mb-3">
                                <i class="bi bi-link-45deg me-1"></i>
                                <a href="#encodeForHTMLAttribute(blog.website_link)#" target="_blank" rel="noopener noreferrer">#encodeForHTML(blog.website_link)#</a>
                            </p>
                        </cfif>
                        <cfif NOT structKeyExists(url, "postid")>
                            <cfloop query="#blog#">
                                <button class="btn btn-secondary mb-3 c-title">#blog.category_title#</button>
                            </cfloop>
                        <cfelse>
                             <button class="btn btn-secondary mb-3 c-title">#blog.category_title#</button>
                        </cfif>
                    </div>
                </div>
            </div>
        </div>

        <cfset isEditing = prc.keyExists("editComment") AND isQuery(prc.editComment) AND prc.editComment.recordCount />
        <cfset isLoggedIn = structKeyExists(session, "userId") AND len(trim(session.userId)) />
        <section id="comments-section" class="mt-4 mb-5">
            <cfif rc.keyExists("likeMessage") AND len(trim(rc.likeMessage))>
                <script>
                    document.addEventListener("DOMContentLoaded", function(){
                        window.showModernToast("info", "#encodeForJavaScript(rc.likeMessage)#");
                    });
                </script>
            </cfif>
            <div class="d-flex align-items-center justify-content-between mb-3 pb-2 border-bottom">
                <h5 class="mb-0 fw-semibold">
                    <i class="bi bi-chat-left-text me-2 text-primary"></i>Comments
                    <span class="badge rounded-pill bg-primary ms-2">#comment.recordCount#</span>
                </h5>
            </div>

            <cfif comment.recordCount>
                <div class="d-flex flex-column gap-3 mb-4">
                    <cfloop query="#comment#">
                        <cfset authorInitial = len(trim(comment.name)) ? uCase(left(trim(comment.name), 1)) : "?" />
                        <div class="card border-0 shadow-sm bg-light-subtle">
                            <div class="card-body p-3 p-md-4">
                                <div class="d-flex flex-wrap justify-content-between align-items-start gap-2 mb-2">
                                    <div class="d-flex align-items-start gap-3">
                                        <div class="rounded-circle bg-primary text-white d-flex align-items-center justify-content-center fw-bold flex-shrink-0" style="width: 40px; height: 40px;">
                                            #encodeForHTML(authorInitial)#
                                        </div>
                                        <div>
                                            <h6 class="mb-1 fw-bold text-dark text-break">#encodeForHTML(comment.name)#</h6>
                                            <div class="d-flex flex-wrap align-items-center gap-2 small text-muted">
                                                <span class="text-break"><i class="bi bi-envelope me-1"></i>#encodeForHTML(comment.email)#</span>
                                                <cfif len(trim(comment.website))>
                                                    <span class="text-break"><i class="bi bi-globe me-1"></i><a href="#encodeForHTMLAttribute(comment.website)#" target="_blank" rel="noopener noreferrer" class="text-decoration-none">#encodeForHTML(comment.website)#</a></span>
                                                </cfif>
                                                <cfif isDate(comment.createdAt)>
                                                    <span><i class="bi bi-calendar3 me-1"></i>#DateFormat(comment.createdAt, "mmmm dd, yyyy")#</span>
                                                </cfif>
                                            </div>
                                        </div>
                                    </div>
                                    <div class="d-flex align-items-start gap-2 flex-shrink-0">
                                        <div class="d-flex flex-column align-items-center">
                                            <form method="post" action="#event.buildLink('main.blogdetails?postid=#blog.id#')#" class="m-0">
                                                <input type="hidden" name="likeComment" value="#encodeForHTMLAttribute(comment.id)#">
                                                <cfset hasLiked = structKeyExists(comment, "user_liked") AND comment.user_liked EQ 1 />
                                                <cfset likeCount = structKeyExists(comment, "like_count") AND isNumeric(comment.like_count) ? comment.like_count : 0 />
                                                <button type="submit" class="btn btn-sm #hasLiked ? 'btn-primary' : 'btn-outline-secondary'#" title="#isLoggedIn ? (hasLiked ? 'Unlike comment' : 'Like comment') : 'Login to like'#">
                                                    <i class="bi #hasLiked ? 'bi-hand-thumbs-up-fill' : 'bi-hand-thumbs-up'# me-1"></i>#hasLiked ? 'Liked' : 'Like'#
                                                </button>
                                            </form>
                                            <small class="text-muted fw-semibold mt-1" data-like-count="#likeCount#">#likeCount#</small>
                                        </div>
                                        <a href="#event.buildLink('main.blogdetails?postid=#blog.id#&editComment=#comment.id###comment_form_section')#" class="btn btn-sm btn-outline-primary">
                                            <i class="bi bi-pencil-square me-1"></i>Edit
                                        </a>
                                        <form method="post" action="#event.buildLink('main.blogdetails?postid=#blog.id#')#" class="m-0" data-swal-confirm="Are you sure you want to delete this comment?">
                                            <input type="hidden" name="deleteComment" value="#encodeForHTMLAttribute(comment.id)#">
                                            <button type="submit" class="btn btn-sm btn-outline-danger">
                                                <i class="bi bi-trash me-1"></i>Delete
                                            </button>
                                        </form>
                                    </div>
                                </div>
                                <p class="mb-0 mt-2 text-body text-break" style="white-space: pre-line;">#encodeForHTML(comment.description)#</p>
                            </div>
                        </div>
                    </cfloop>
                </div>
            <cfelse>
                <div class="card border-0 bg-light text-center p-4 mb-4">
                    <p class="text-muted mb-0">No comments yet. Be the first to leave a reply!</p>
                </div>
            </cfif>

            <div id="comment_form_section" class="card border-0 shadow-sm">
                <div class="card-header bg-white border-bottom py-3">
                    <h5 class="mb-0 fw-semibold">
                        <cfif isEditing>
                            <i class="bi bi-pencil-square me-2 text-primary"></i>Edit Comment
                        <cfelse>
                            <i class="bi bi-reply me-2 text-success"></i>Leave a Reply
                        </cfif>
                    </h5>
                </div>
                <div class="card-body p-3 p-md-4">
                    <form method="post" id="comment_form" action="#event.buildLink('main.blogdetails?postid=#blog.id#')#">
                        <cfif isEditing>
                            <input type="hidden" name="commentId" value="#encodeForHTMLAttribute(prc.editComment.id)#">
                        </cfif>
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label fw-medium">Name <span class="text-danger">*</span></label>
                                <input type="text" name="name" class="form-control" value="#isEditing ? encodeForHTMLAttribute(prc.editComment.name) : ''#" placeholder="Your name">
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-medium">Email <span class="text-danger">*</span></label>
                                <input type="text" name="email" class="form-control" value="#isEditing ? encodeForHTMLAttribute(prc.editComment.email) : ''#" placeholder="you@example.com">
                            </div>
                            <div class="col-12">
                                <label class="form-label fw-medium">Website</label>
                                <input type="text" name="website" class="form-control" value="#isEditing ? encodeForHTMLAttribute(prc.editComment.website) : ''#" placeholder="https://example.com (optional)">
                            </div>
                            <div class="col-12">
                                <label class="form-label fw-medium">Comments <span class="text-danger">*</span></label>
                                <textarea rows="4" name="comments" class="form-control" placeholder="Write your comment here...">#isEditing ? encodeForHTML(prc.editComment.description) : ''#</textarea>
                            </div>
                            <div class="col-12 d-flex flex-wrap gap-2 mt-3">
                                <cfif isEditing>
                                    <button class="btn btn-primary px-4" name="updateComment" type="submit">
                                        <i class="bi bi-check-lg me-1"></i>Update Comment
                                    </button>
                                    <a href="#event.buildLink('main.blogdetails?postid=#blog.id###comments-section')#" class="btn btn-outline-secondary px-3">Cancel</a>
                                <cfelse>
                                    <button class="btn btn-success px-4" name="comment" type="submit">
                                        <i class="bi bi-send me-1"></i>Submit Comment
                                    </button>
                                </cfif>
                            </div>
                        </div>
                    </form>
                </div>
            </div>
        </section>
    </div>
    </cfif>
</cfoutput>
