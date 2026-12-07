<cfoutput>
    <div class="container mt-1 p-3 p-md-5">
        <div class="text-end">
            <a href="#event.buildLink('post.post_list')#" class="btn btn-info">Back</a>
        </div>
        <cfset commentlist = prc.commentlist />
        <div class="pt-2 pb-2">
            <h4>Comment List</h4>
        </div>
        <cfif commentlist.recordCount>
            <cfloop query="#commentlist#">
                <div class="container commenthover p-3 mb-3 border rounded">
                    <div class="d-flex flex-wrap align-items-center gap-2 text-break">
                        <span class="fw-bold">Name:</span><span>#encodeForHTML(commentlist.name)#</span> |
                        <span class="fw-bold">E-mail:</span><span>#encodeForHTML(commentlist.email)#</span>
                        <cfif commentlist.website != "">
                            | <span class="fw-bold">Website:</span><span>#encodeForHTML(commentlist.website)#</span>
                        </cfif>
                    </div>
                    <div class="mt-2">
                        <p class="text-break">#encodeForHTML(commentlist.description)#</p>
                        <div class="d-flex flex-wrap align-items-center gap-2">
                            <cfif isDate(commentlist.createdAt)>
                                <cfset date = DateFormat(commentlist.createdAt, "mmmm-dd-yyyy") />
                                <p class="me-2">Posted #date#</p> | 
                            </cfif>
                            <a href="#event.buildLink("admin.bloglist?id=#commentlist.id#&delete")#" class="bg text-dark ms-2" data-swal-confirm="Are you sure you want to delete this comment?">Delete</a>
                        </div>
                    </div>
                </div>
            </cfloop>
        </cfif>
    </div>
</cfoutput>