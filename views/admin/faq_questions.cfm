<cfoutput>
    <div class="container-fluid px-3 px-md-4 pb-5">
        <div class="bg-primary text-white rounded p-3 mb-4 shadow-sm d-flex align-items-center justify-content-between">
            <h1 class="h4 mb-0 d-flex align-items-center"><img src="assets/images/faq.png" width="24" height="24" class="me-2" style="object-fit: contain;">User FAQ Questions (Admin Only)</h1>
            <span class="badge bg-light text-primary fw-semibold">#prc.questions.recordCount# Total</span>
        </div>

        <cfif prc.questions.recordCount>
            <div class="card border-0 shadow-sm">
                <div class="table-responsive">
                    <table class="table table-hover align-middle mb-0">
                        <thead class="table-light">
                            <tr>
                                <th style="width: 14%;">User</th>
                                <th style="width: 30%;">Question</th>
                                <th style="width: 42%;">AI Answer (Database Only)</th>
                                <th style="width: 14%;">Asked At</th>
                            </tr>
                        </thead>
                        <tbody>
                            <cfloop query="#prc.questions#">
                                <tr>
                                    <td class="small fw-semibold">#encodeForHTML(prc.questions.username ?: 'User')#</td>
                                    <td class="small">#encodeForHTML(prc.questions.question)#</td>
                                    <td class="small text-muted" style="white-space: pre-wrap;">#encodeForHTML(prc.questions.answer)#</td>
                                    <td class="small text-muted">#isDate(prc.questions.createdAt) ? DateTimeFormat(prc.questions.createdAt, "mmm dd, yyyy hh:nn tt") : ""#</td>
                                </tr>
                            </cfloop>
                        </tbody>
                    </table>
                </div>
            </div>
        <cfelse>
            <div class="alert alert-info">No user questions have been asked yet.</div>
        </cfif>
    </div>
</cfoutput>
