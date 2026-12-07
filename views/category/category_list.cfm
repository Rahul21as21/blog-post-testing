<cfoutput>
    <cfset categoryList = prc.categoryList />

    <div class="category_list container-fluid px-3 px-md-4 pb-5">
        <div class="bg-primary text-white rounded p-3 mb-4 shadow-sm d-flex flex-wrap align-items-center justify-content-between gap-2">
            <div class="d-flex align-items-center gap-2">
                <i class="bi bi-tags fs-4"></i>
                <h1 class="h4 mb-0">All Categories</h1>
            </div>
            <div class="d-flex align-items-center gap-2">
                <span class="badge bg-light text-primary fw-semibold">#categoryList.recordCount# #categoryList.recordCount EQ 1 ? 'Category' : 'Categories'#</span>
                <a href="#event.buildLink('category.addedit_category')#" class="btn btn-sm btn-light text-primary fw-semibold">
                    <i class="bi bi-plus-circle me-1"></i>Add Category
                </a>
            </div>
        </div>

        <div class="card border-0 shadow-sm category_table">
            <div class="card-header bg-white fw-semibold py-3 d-flex align-items-center justify-content-between">
                <span><i class="bi bi-collection me-2 text-primary"></i>Manage Categories</span>
                <span class="text-muted small fw-normal">Click a category or Edit to update it</span>
            </div>
            <div class="card-body p-0">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr class="text-uppercase small text-muted">
                                <th class="ps-3 ps-md-4">Name</th>
                                <th class="text-end pe-3 pe-md-4 text-nowrap" style="width: 190px;">Actions</th>
                            </tr>
                        </thead>
                        <tbody>
                            <cfif categoryList.recordCount>
                                <cfloop query="#categoryList#">
                                    <tr>
                                        <td class="ps-3 ps-md-4">
                                            <a href="#event.buildLink('category.addedit_category?id=#categoryList.id#&edit')#" class="fw-semibold text-dark text-decoration-none d-inline-flex align-items-center gap-2">
                                                <span class="badge bg-primary-subtle text-primary border"><i class="bi bi-tag-fill"></i></span>
                                                #encodeForHTML(categoryList.category_title)#
                                            </a>
                                        </td>
                                        <td class="text-end pe-3 pe-md-4 text-nowrap">
                                            <div class="d-inline-flex flex-nowrap align-items-center justify-content-end gap-2">
                                                <a href="#event.buildLink('category.addedit_category?id=#categoryList.id#&edit')#" class="btn btn-sm btn-outline-primary fw-semibold d-inline-flex align-items-center text-nowrap">
                                                    <img src="assets/images/image2.jpg" width="18" height="18" class="me-1 rounded-1" alt="">Edit
                                                </a>
                                                <a href="#event.buildLink('category.category_list?id=#categoryList.id#&delete')#"
                                                   data-swal-confirm="Are you sure you want to delete this category?"
                                                   class="btn btn-sm btn-outline-danger fw-semibold d-inline-flex align-items-center text-nowrap">
                                                    <img src="assets/images/image3.jpg" width="18" height="18" class="me-1 rounded-1" alt="">Delete
                                                </a>
                                            </div>
                                        </td>
                                    </tr>
                                </cfloop>
                            <cfelse>
                                <tr>
                                    <td colspan="2" class="text-center text-muted py-5">
                                        <i class="bi bi-tags fs-2 d-block mb-2"></i>
                                        No categories found.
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
