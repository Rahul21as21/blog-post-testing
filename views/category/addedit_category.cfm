<cfoutput>
    <cfset isEditMode = structKeyExists(url, "edit") />
    <cfif isEditMode>
        <cfset edit_content = prc.edit_content />
        <cfset category_title = edit_content.category_title />
        <cfset category_description = edit_content.category_description />
    <cfelse>
        <cfset category_title = "" />
        <cfset category_description = "" /> 
    </cfif>

    <div class="container-fluid px-3 px-md-4 pb-5"
        <div class="bg-primary text-white rounded p-3 mb-4 shadow-sm d-flex flex-wrap align-items-center justify-content-between gap-2">
            <div class="d-flex align-items-center gap-2">
                <i class="bi #isEditMode ? 'bi-pencil-square' : 'bi-folder-plus'# fs-4"></i>
                <h1 class="h4 mb-0">#isEditMode ? 'Edit Category' : 'Create New Category'#</h1>
            </div>
            <div class="d-flex align-items-center gap-2">
                <span class="badge bg-light text-primary fw-semibold">#isEditMode ? 'Editing Mode' : 'New Category'#</span>
                <a href="#event.buildLink('category.category_list')#" class="btn btn-sm btn-outline-light fw-semibold">
                    <i class="bi bi-arrow-left me-1"></i>Back to Categories
                </a>
            </div>
        </div>

        <form method="post" id="category_form">
            <div class="card border-0 shadow-sm">
                <div class="card-header bg-white fw-semibold py-3 d-flex align-items-center justify-content-between">
                    <span><i class="bi bi-tags me-2 text-primary"></i>#isEditMode ? 'Edit Category Details' : 'Category Details'#</span>
                    <span id="catTitleCount" class="badge bg-light text-secondary border">0 chars</span>
                </div>
                <div class="card-body p-3 p-md-4">
                    <div class="row g-4">
                        <div class="col-12 col-lg-8">
                            <div class="mb-4">
                                <label for="catTitleField" class="form-label fw-semibold">Category Title <span class="text-danger">*</span></label>
                                <input type="text" id="catTitleField" name="category_title" class="title form-control form-control-lg" value="#encodeForHTMLAttribute(category_title)#" placeholder="e.g., ColdFusion, DevOps, Tutorials..." />
                                <div class="form-text">Short, clear names work best in navigation filters and post badges.#now##</div>
                            </div>

                            <div class="mb-2">
                                <label for="catDescField" class="form-label fw-semibold">Description <span class="text-muted fw-normal small">(optional)</span></label>
                                <textarea id="catDescField" rows="5" class="form-control" name="category_description" placeholder="Briefly describe what topics belong in this category...">#encodeForHTML(category_description)#</textarea>
                            </div>
                            <div class="text-muted small pt-2 border-top d-flex justify-content-between">
                                <span id="catDescCount">0 characters</span>
                                <span>Used in admin category management</span>
                            </div>
                        </div>

                        <div class="col-12 col-lg-4">
                            <div class="mb-4">
                                <label class="form-label fw-semibold">Badge Preview</label>
                                <div class="p-3 rounded bg-light border text-center">
                                    <span id="catBadgePreview" class="badge bg-secondary fs-6 px-3 py-2">#len(trim(category_title)) ? encodeForHTML(category_title) : 'Category Name'#</span>
                                </div>
                                <div class="form-text mt-2">How this category appears on blog cards.</div>
                            </div>

                            <div class="d-grid gap-2">
                                <button type="submit" class="btn btn-success fw-semibold py-2" name="submit">
                                    <i class="bi bi-check2-circle me-1"></i>#isEditMode ? 'Update Category' : 'Save Category'#
                                </button>
                                <a href="#event.buildLink('category.category_list')#" class="btn btn-outline-secondary btn-sm">Cancel</a>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </form>
    </div>

    <script>
        (function () {
            const titleEl = document.getElementById('catTitleField');
            const titleCount = document.getElementById('catTitleCount');
            const badgePreview = document.getElementById('catBadgePreview');
            const descEl = document.getElementById('catDescField');
            const descCount = document.getElementById('catDescCount');

            function syncTitle() {
                if (!titleEl) return;
                const val = titleEl.value.trim();
                if (titleCount) titleCount.textContent = val.length + ' chars';
                if (badgePreview) badgePreview.textContent = val || 'Category Name';
            }

            function syncDesc() {
                if (!descEl || !descCount) return;
                descCount.textContent = descEl.value.trim().length + ' characters';
            }

            if (titleEl) {
                titleEl.addEventListener('input', syncTitle);
                syncTitle();
            }
            if (descEl) {
                descEl.addEventListener('input', syncDesc);
                syncDesc();
            }
        })();
    </script>
</cfoutput>
