<cfoutput>
    <cfset category_list = prc.categoryList />
    <cfset isEditMode = structKeyExists(url, "edit") />
    <cfif isEditMode>
        <cfset edit_post = prc.edit_post />
        <cfset categories_list = prc.category_mapping />
        <cfset post_title = edit_post.post_title />
        <cfset post_description = edit_post.post_description />
        <cfset post_image = structKeyExists(edit_post, "image_path") ? edit_post.image_path : "" />
        <cfset website_link = structKeyExists(edit_post, "website_link") ? edit_post.website_link : "" />
        <cfset author_name = structKeyExists(edit_post, "author_name") ? edit_post.author_name : "" />
        <cfset short_summary = structKeyExists(edit_post, "short_summary") ? edit_post.short_summary : "" />
    <cfelse>
        <cfset post_title = "" />
        <cfset post_description = "" />
        <cfset post_image = "" />
        <cfset website_link = "" />
        <cfset author_name = "" />
        <cfset short_summary = "" />
        <cfset categories_list = "" />
    </cfif>

    <div class="container-fluid px-3 px-md-4 pb-5">
        <div class="bg-primary text-white rounded p-3 mb-4 shadow-sm d-flex flex-wrap align-items-center justify-content-between gap-2">
            <div class="d-flex align-items-center gap-2">
                <i class="bi #isEditMode ? 'bi-pencil-square' : 'bi-file-earmark-plus'# fs-4"></i>
                <div>
                    <h1 class="h4 mb-0">#isEditMode ? 'Edit Blog Post' : 'Create New Post'#</h1>
                </div>
            </div>
            <div class="d-flex align-items-center gap-2">
                <span class="badge bg-light text-primary fw-semibold">#isEditMode ? 'Editing Mode' : 'New Post'#</span>
                <a href="#event.buildLink('post.post_list')#" class="btn btn-sm btn-outline-light fw-semibold">
                    <i class="bi bi-arrow-left me-1"></i>Back to Posts
                </a>
            </div>
        </div>

        <form method="post" id="post_form" enctype="multipart/form-data">
            <div class="card border-0 shadow-sm">
                <div class="card-header bg-white fw-semibold py-3 d-flex align-items-center justify-content-between">
                    <span><i class="bi bi-journal-text me-2 text-primary"></i>#isEditMode ? 'Edit Blog Post Details' : 'Blog Post Details'#</span>
                    <span id="postTitleCount" class="badge bg-light text-secondary border">0 chars</span>
                </div>
                <div class="card-body p-3 p-md-4">
                    <div class="row g-4">
                        <div class="col-12 col-lg-8">
                            <div class="mb-4">
                                <label for="postTitleField" class="form-label fw-semibold">Post Title <span class="text-danger">*</span></label>
                                <input type="text" id="postTitleField" name="post_title" class="form-control form-control-lg" value="#encodeForHTMLAttribute(post_title)#" placeholder="Write a clear, engaging headline..." />
                                <div class="form-text">Aim for 40–65 characters for best readability in blog cards.</div>
                            </div>

                            <div class="mb-4">
                                <label for="shortSummaryField" class="form-label fw-semibold">Short Summary <span class="text-danger">*</span></label>
                                <input type="text" id="shortSummaryField" name="short_summary" maxlength="255" class="form-control" value="#encodeForHTMLAttribute(short_summary)#" placeholder="Brief 1–2 sentence summary for blog cards..." />
                            </div>

                            <div class="mb-2">
                                <label for="postDescriptionField" class="form-label fw-semibold">Content <span class="text-danger">*</span></label>
                                <textarea id="postDescriptionField" rows="12" name="post_description" class="form-control" placeholder="Write your article content here...">#encodeForHTML(post_description)#</textarea>
                            </div>
                            <div class="d-flex justify-content-between align-items-center text-muted small pt-2 border-top">
                                <span id="postWordStats">0 words &middot; 0 min read</span>
                                <span>Supports plain text &amp; HTML</span>
                            </div>
                        </div>

                        <div class="col-12 col-lg-4">
                            <div class="mb-3">
                                <label for="category_listing" class="form-label fw-semibold">Categories <span class="text-danger">*</span></label>
                                <cfif category_list.recordCount>
                                    <select id="category_listing" class="js-example-basic-multiple form-select" name="categories" multiple="multiple" style="width: 100%;">
                                        <cfloop query="#category_list#">
                                            <cfset isCatSelected = false />
                                            <cfif isEditMode>
                                                <cfloop query="#categories_list#">
                                                    <cfif categories_list.categoryId EQ category_list.id>
                                                        <cfset isCatSelected = true />
                                                    </cfif>
                                                </cfloop>
                                            </cfif>
                                            <option value="#id#" #isCatSelected ? 'selected' : ''#>#encodeForHTML(category_title)#</option>
                                        </cfloop>
                                    </select>
                                <cfelse>
                                    <div class="alert alert-warning small mb-0">No categories available.</div>
                                </cfif>
                            </div>

                            <div class="mb-3">
                                <label for="authorNameField" class="form-label fw-semibold">Author Name <span class="text-danger">*</span></label>
                                <div class="input-group">
                                    <span class="input-group-text bg-light"><i class="bi bi-person"></i></span>
                                    <input type="text" id="authorNameField" name="author_name" maxlength="100" class="form-control" value="#encodeForHTMLAttribute(author_name)#" placeholder="e.g. Jane Doe" />
                                </div>
                            </div>

                            <div class="mb-3">
                                <label for="websiteLinkField" class="form-label fw-semibold">Website Link <span class="text-muted fw-normal small">(optional)</span></label>
                                <div class="input-group">
                                    <span class="input-group-text bg-light"><i class="bi bi-link-45deg"></i></span>
                                    <input type="url" id="websiteLinkField" name="website_link" class="form-control" value="#encodeForHTMLAttribute(website_link)#" placeholder="https://example.com" />
                                </div>
                            </div>

                            <div class="mb-4">
                                <label for="postImageInput" class="form-label fw-semibold">Featured Image <span class="text-muted fw-normal small">(optional)</span></label>
                                <div class="p-3 border rounded bg-light text-center mb-2">
                                    <img id="postImagePreview"
                                         src="#len(trim(post_image)) ? encodeForHTMLAttribute(post_image) : 'data:image/gif;base64,R0lGODlhAQABAIAAAAAAAP///yH5BAEAAAAALAAAAAABAAEAAAIBRAA7'#"
                                         alt="Featured thumbnail preview"
                                         class="img-fluid rounded shadow-sm #len(trim(post_image)) ? '' : 'd-none'#"
                                         style="max-height: 150px; object-fit: cover;" />
                                    <div id="postImagePlaceholder" class="text-muted small py-2 #len(trim(post_image)) ? 'd-none' : ''#">
                                        <i class="bi bi-cloud-arrow-up fs-2 d-block mb-1 text-primary"></i>
                                        Select an image to preview
                                    </div>
                                </div>
                                <input type="file" id="postImageInput" name="post_image" class="form-control form-control-sm" accept="image/*" />
                            </div>

                            <div class="d-grid gap-2">
                                <button type="submit" class="btn btn-success fw-semibold py-2" name="save">
                                    <i class="bi bi-check2-circle me-1"></i>#isEditMode ? 'Update & Publish Post' : 'Save & Publish Post'#
                                </button>
                                <button type="submit" class="btn btn-outline-primary fw-semibold py-2" name="save_draft">
                                    <i class="bi bi-file-earmark-text me-1"></i>Save as Draft
                                </button>
                                <a href="#event.buildLink('post.post_list')#" class="btn btn-outline-secondary btn-sm">Cancel</a>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </form>
    </div>

    <script>
        (function () {
            const titleEl = document.getElementById('postTitleField');
            const titleCount = document.getElementById('postTitleCount');
            const descEl = document.getElementById('postDescriptionField');
            const wordStats = document.getElementById('postWordStats');
            const imgInput = document.getElementById('postImageInput');
            const imgPreview = document.getElementById('postImagePreview');
            const imgPlaceholder = document.getElementById('postImagePlaceholder');

            function updateTitleStats() {
                if (!titleEl || !titleCount) return;
                const len = titleEl.value.trim().length;
                titleCount.textContent = len + ' chars';
            }

            function updateWordStats() {
                if (!descEl || !wordStats) return;
                const text = descEl.value.trim();
                const words = text ? text.split(/\s+/).filter(Boolean).length : 0;
                const mins = words ? Math.max(1, Math.ceil(words / 200)) : 0;
                wordStats.textContent = words + ' words · ' + mins + ' min read';
            }

            if (titleEl) {
                titleEl.addEventListener('input', updateTitleStats);
                updateTitleStats();
            }
            if (descEl) {
                descEl.addEventListener('input', updateWordStats);
                updateWordStats();
            }
            if (imgInput && imgPreview && imgPlaceholder) {
                imgInput.addEventListener('change', function () {
                    const file = this.files && this.files[0];
                    if (file) {
                        const reader = new FileReader();
                        reader.onload = function (e) {
                            imgPreview.src = e.target.result;
                            imgPreview.classList.remove('d-none');
                            imgPlaceholder.classList.add('d-none');
                        };
                        reader.readAsDataURL(file);
                    }
                });
            }
        })();
    </script>
</cfoutput>
