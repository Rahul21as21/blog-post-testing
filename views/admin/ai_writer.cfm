<cfoutput>
    <style>
        .ai-speech-cloud {
            position: relative;
            background: ##f0f7ff;
            border: 1px solid ##cfe2ff;
            border-radius: 1rem;
            padding: 0.65rem 0.9rem;
            font-size: 0.85rem;
            color: ##1e3a5f;
            box-shadow: 0 2px 6px rgba(13, 110, 253, 0.08);
        }
        .ai-speech-cloud::before {
            content: "";
            position: absolute;
            left: -8px;
            top: 16px;
            width: 14px;
            height: 14px;
            background: ##f0f7ff;
            border-left: 1px solid ##cfe2ff;
            border-bottom: 1px solid ##cfe2ff;
            transform: rotate(45deg);
        }
    </style>
    <div class="container-fluid px-3 px-md-4 pb-5">
        <div class="bg-primary text-white rounded p-3 mb-4 shadow-sm d-flex align-items-center justify-content-between">
            <h1 class="h4 mb-0 d-flex align-items-center"><img src="assets/images/ai_image (1).png" width="34" height="34" class="me-2" style="object-fit: contain;">AI Blog Writer</h1>
            <span class="badge #prc.isAiConfigured ? 'bg-success' : 'bg-warning text-dark'# fw-semibold">
                #prc.isAiConfigured ? 'Gemini Connected' : 'API Key Needed'#
            </span>
        </div>

        <cfif NOT prc.isAiConfigured>
            <div class="alert alert-warning">
                <strong>Setup Required:</strong> Add your Google AI Studio (Gemini) API key to <code>config/ai_config.json</code> (under <code>geminiApiKey</code>) to enable AI draft generation.
            </div>
        </cfif>

        <div id="aiAlertBox" class="d-none"></div>

        <div class="card border-0 shadow-sm mb-4" style="min-height: 20vh;">
            <div class="card-body d-flex align-items-center justify-content-center gap-3 gap-md-4 py-3 px-3 px-md-4">
                <img src="assets/images/ai_image (1).png" width="115" height="115" class="flex-shrink-0" style="object-fit: contain;" alt="AI Robot">
                <div class="ai-speech-cloud flex-grow-1" style="max-width: 780px;">
                    <div class="fw-semibold mb-1">AI Blog Assistant</div>
                    <div>Enter a topic, pick your tone &amp; length on the left to generate a draft, then review or customize it on the right and save it to <strong>Drafts</strong> for admin verification before publishing live.</div>
                </div>
            </div>
        </div>

        <div class="row g-4">
            <div class="col-12 col-lg-4">
                <div class="card border-0 shadow-sm">
                    <div class="card-header bg-white fw-semibold py-3">
                        <i class="bi bi-sliders me-2 text-primary"></i>1. AI Prompt Settings
                    </div>
                    <div class="card-body">
                        <form id="aiGenerateForm" method="post" action="#event.buildLink('admin.ai_writer')#">
                            <div class="mb-3">
                                <label for="aiTopic" class="form-label fw-semibold">Topic / Prompt</label>
                                <input type="text" id="aiTopic" name="topic" value="#encodeForHTMLAttribute(prc.topic)#" class="form-control" placeholder="e.g., ColdFusion REST APIs..." required />
                            </div>
                            <div class="mb-3">
                                <label for="aiTone" class="form-label fw-semibold">Tone</label>
                                <select id="aiTone" name="tone" class="form-select">
                                    <option value="Professional" #prc.tone EQ 'Professional' ? 'selected' : ''#>Professional</option>
                                    <option value="Casual" #prc.tone EQ 'Casual' ? 'selected' : ''#>Casual &amp; Friendly</option>
                                    <option value="Technical" #prc.tone EQ 'Technical' ? 'selected' : ''#>Technical Deep Dive</option>
                                </select>
                            </div>
                            <div class="mb-3">
                                <label for="aiLength" class="form-label fw-semibold">Length</label>
                                <select id="aiLength" name="length" class="form-select">
                                    <option value="Short" #prc.length EQ 'Short' ? 'selected' : ''#>Short (200–300 words)</option>
                                    <option value="Medium" #prc.length EQ 'Medium' ? 'selected' : ''#>Medium (350–500 words)</option>
                                    <option value="Detailed" #prc.length EQ 'Detailed' ? 'selected' : ''#>Detailed (600–800 words)</option>
                                </select>
                            </div>
                            <button type="submit" id="generateDraftBtn" name="generateDraft" value="1" class="btn btn-primary w-100 fw-semibold">
                                <span class="btn-label"><i class="bi bi-stars me-1"></i>Generate Draft</span>
                                <span class="btn-spinner d-none"><span class="spinner-border spinner-border-sm me-1" role="status" aria-hidden="true"></span>Generating...</span>
                            </button>
                        </form>
                    </div>
                </div>

                <div class="card border-0 shadow-sm mt-4">
                    <div class="card-header bg-white fw-semibold py-3 d-flex align-items-center justify-content-between">
                        <span><i class="fa-solid fa-fire text-danger me-2"></i>Popular Topics Inspiration</span>
                        <button type="button" id="refreshPopularBtn" class="btn btn-sm btn-outline-secondary" title="Load different popular posts">
                            <i class="bi bi-arrow-clockwise me-1"></i>Refresh
                        </button>
                    </div>
                    <div id="popularIdeasList" class="list-group list-group-flush">
                        <cfif prc.popularIdeas.recordCount>
                            <cfloop query="#prc.popularIdeas#">
                                <div class="list-group-item d-flex align-items-center justify-content-between gap-2 py-2">
                                    <div class="text-truncate small">
                                        <div class="fw-semibold text-truncate" title="#encodeForHTMLAttribute(prc.popularIdeas.post_title)#">#encodeForHTML(prc.popularIdeas.post_title)#</div>
                                        <span class="text-muted">#prc.popularIdeas.comment_count# #prc.popularIdeas.comment_count EQ 1 ? 'comment' : 'comments'#</span>
                                    </div>
                                    <button type="button" class="btn btn-sm btn-outline-primary flex-shrink-0 use-popular-topic" data-topic="#encodeForHTMLAttribute(prc.popularIdeas.post_title)#">
                                        Use
                                    </button>
                                </div>
                            </cfloop>
                        <cfelse>
                            <div class="list-group-item small text-muted">No popular posts yet.</div>
                        </cfif>
                    </div>
                </div>
            </div>

            <div class="col-12 col-lg-8">
                <div class="card border-0 shadow-sm">
                    <div class="card-header bg-white fw-semibold py-3">
                        <i class="bi bi-file-earmark-text me-2 text-primary"></i>2. Review &amp; Publish Draft
                    </div>
                    <div class="card-body">
                        <form id="aiPublishForm" method="post" action="#event.buildLink('admin.ai_writer')#">
                            <div class="mb-3">
                                <label for="draftTitle" class="form-label fw-semibold">Blog Title</label>
                                <input type="text" id="draftTitle" name="draftTitle" value="#encodeForHTMLAttribute(prc.draftTitle)#" class="form-control" placeholder="Generated title will appear here..." required />
                            </div>
                            <div class="mb-3">
                                <label class="form-label fw-semibold">Categories</label>
                                <div class="d-flex flex-wrap gap-3 p-2 border rounded bg-light">
                                    <cfloop query="#prc.categoryList#">
                                        <cfset isCatChecked = listFindNoCase(prc.selectedCategories, prc.categoryList.id) GT 0 />
                                        <div class="form-check">
                                            <input class="form-check-input" type="checkbox" name="categories" id="cat_#prc.categoryList.id#" value="#encodeForHTMLAttribute(prc.categoryList.id)#" #isCatChecked ? 'checked' : ''# />
                                            <label class="form-check-label small" for="cat_#prc.categoryList.id#">#encodeForHTML(prc.categoryList.category_title)#</label>
                                        </div>
                                    </cfloop>
                                </div>
                            </div>
                            <div class="mb-3">
                                <label for="draftDescription" class="form-label fw-semibold">Blog Content</label>
                                <textarea id="draftDescription" name="draftDescription" rows="9" class="form-control" placeholder="Generated blog content will appear here..." required>#encodeForHTML(prc.draftDescription)#</textarea>
                            </div>
                            <button type="submit" id="publishDraftBtn" name="publishDraft" value="1" class="btn btn-success fw-semibold px-4">
                                <span class="btn-label"><i class="bi bi-file-earmark-plus me-1"></i>Save to Drafts</span>
                                <span class="btn-spinner d-none"><span class="spinner-border spinner-border-sm me-1" role="status" aria-hidden="true"></span>Saving...</span>
                            </button>
                        </form>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <script>
        (function () {
            const generateUrl = '#encodeForJavaScript(event.buildLink("admin.ai_generate"))#';
            const publishUrl = '#encodeForJavaScript(event.buildLink("admin.ai_publish"))#';
            const popularIdeasUrl = '#encodeForJavaScript(event.buildLink("admin.ai_popular_ideas"))#';
            const alertBox = document.getElementById('aiAlertBox');
            const genForm = document.getElementById('aiGenerateForm');
            const pubForm = document.getElementById('aiPublishForm');
            const genBtn = document.getElementById('generateDraftBtn');
            const pubBtn = document.getElementById('publishDraftBtn');
            const titleEl = document.getElementById('draftTitle');
            const bodyEl = document.getElementById('draftDescription');
            const popularListEl = document.getElementById('popularIdeasList');
            const refreshPopularBtn = document.getElementById('refreshPopularBtn');
            let popularOffset = 3;

            function showAlert(type, msg) {
                alertBox.className = 'alert alert-' + type;
                alertBox.textContent = msg;
            }

            function setLoading(btn, loading) {
                btn.disabled = loading;
                btn.querySelector('.btn-label').classList.toggle('d-none', loading);
                btn.querySelector('.btn-spinner').classList.toggle('d-none', !loading);
            }

            function bindUseButtons() {
                document.querySelectorAll('.use-popular-topic').forEach(btn => {
                    btn.addEventListener('click', function () {
                        const topicInput = document.getElementById('aiTopic');
                        topicInput.value = 'Follow-up on: ' + (this.dataset.topic || '');
                        topicInput.focus();
                    });
                });
            }
            bindUseButtons();

            if (refreshPopularBtn && popularListEl) {
                refreshPopularBtn.addEventListener('click', async function () {
                    refreshPopularBtn.disabled = true;
                    try {
                        const sep = popularIdeasUrl.includes('?') ? '&' : '?';
                        const res = await fetch(popularIdeasUrl + sep + 'offset=' + popularOffset);
                        const data = await res.json();
                        if (data.success && Array.isArray(data.items) && data.items.length) {
                            popularOffset = data.nextOffset || 0;
                            popularListEl.innerHTML = '';
                            data.items.forEach(item => {
                                const row = document.createElement('div');
                                row.className = 'list-group-item d-flex align-items-center justify-content-between gap-2 py-2';
                                const info = document.createElement('div');
                                info.className = 'text-truncate small';
                                const titleDiv = document.createElement('div');
                                titleDiv.className = 'fw-semibold text-truncate';
                                titleDiv.title = item.title;
                                titleDiv.textContent = item.title;
                                const countSpan = document.createElement('span');
                                countSpan.className = 'text-muted';
                                countSpan.textContent = item.comments + (item.comments === 1 ? ' comment' : ' comments');
                                info.appendChild(titleDiv);
                                info.appendChild(countSpan);

                                const btn = document.createElement('button');
                                btn.type = 'button';
                                btn.className = 'btn btn-sm btn-outline-primary flex-shrink-0 use-popular-topic';
                                btn.dataset.topic = item.title;
                                btn.textContent = 'Use';

                                row.appendChild(info);
                                row.appendChild(btn);
                                popularListEl.appendChild(row);
                            });
                            bindUseButtons();
                        }
                    } catch (err) {
                        showAlert('danger', 'Unable to refresh popular topics right now.');
                    } finally {
                        refreshPopularBtn.disabled = false;
                    }
                });
            }

            genForm.addEventListener('submit', async function (e) {
                e.preventDefault();
                alertBox.className = 'd-none';
                setLoading(genBtn, true);

                try {
                    const formData = new URLSearchParams(new FormData(genForm));
                    const res = await fetch(generateUrl, {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                        body: formData.toString()
                    });
                    const data = await res.json();
                    if (data.success) {
                        titleEl.value = data.title || '';
                        bodyEl.value = data.description || '';
                        const relatedNote = typeof data.relatedCount === 'number'
                            ? ` (${data.relatedCount} related ${data.relatedCount === 1 ? 'post' : 'posts'} on Home)`
                            : '';
                        showAlert('success', 'AI draft generated! Review or edit below before publishing.' + relatedNote);
                    } else {
                        showAlert('danger', data.error || 'Unable to generate a draft right now. Please try again.');
                    }
                } catch (err) {
                    showAlert('danger', 'Unable to reach the server right now. Please try again.');
                } finally {
                    setLoading(genBtn, false);
                }
            });

            pubForm.addEventListener('submit', async function (e) {
                e.preventDefault();
                alertBox.className = 'd-none';
                const checkedCats = Array.from(pubForm.querySelectorAll('input[name="categories"]:checked')).map(c => c.value);
                if (!checkedCats.length) {
                    showAlert('danger', 'Please select at least one category before publishing.');
                    return;
                }
                setLoading(pubBtn, true);

                try {
                    const params = new URLSearchParams();
                    params.set('draftTitle', titleEl.value.trim());
                    params.set('draftDescription', bodyEl.value.trim());
                    params.set('categories', checkedCats.join(','));

                    const res = await fetch(publishUrl, {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                        body: params.toString()
                    });
                    const data = await res.json();
                    if (data.success) {
                        showAlert('success', data.message || 'Blog post published successfully!');
                        pubForm.reset();
                        genForm.reset();
                    } else {
                        showAlert('danger', data.error || 'Unable to publish right now. Please try again.');
                    }
                } catch (err) {
                    showAlert('danger', 'Unable to reach the server right now. Please try again.');
                } finally {
                    setLoading(pubBtn, false);
                }
            });
        })();
    </script>
</cfoutput>
