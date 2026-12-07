<cfoutput>
    <div class="container mt-5 mb-5">
        <div class="d-flex align-items-center justify-content-between mt-3 mb-4">
            <div class="d-flex align-items-center">
                <img src="assets/images/Firefly_RemoveBackground.png" width="34" height="34" class="me-2" style="object-fit: contain;">
                <h1 class="h4 mb-0">Help Center &amp; FAQ</h1>
            </div>
            <a href="#event.buildLink('main.home')#" class="btn btn-sm btn-outline-primary">
                <i class="bi bi-arrow-left me-1"></i>All Blogs
            </a>
        </div>

        <div class="row g-4">
            <div class="col-12 col-lg-7">
                <div class="card border-0 shadow-sm">
                    <div class="card-header bg-white fw-semibold py-3">
                        <i class="bi bi-book me-2 text-primary"></i>Common Questions
                    </div>
                    <div class="card-body">
                        <div class="accordion" id="faqAccordion">
                            <div class="accordion-item">
                                <h2 class="accordion-header">
                                    <button class="accordion-button" type="button" data-bs-toggle="collapse" data-bs-target="##faq1">
                                        How do I browse blogs by category or month?
                                    </button>
                                </h2>
                                <div id="faq1" class="accordion-collapse collapse show" data-bs-parent="##faqAccordion">
                                    <div class="accordion-body small text-muted">
                                        Open the <strong>Blogs</strong> page and use the <strong>Categories</strong> or <strong>Archives</strong> sidebar panels, or use the top search bar to filter posts by keyword.
                                    </div>
                                </div>
                            </div>
                            <div class="accordion-item">
                                <h2 class="accordion-header">
                                    <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="##faq2">
                                        How can I see the most popular posts?
                                    </button>
                                </h2>
                                <div id="faq2" class="accordion-collapse collapse" data-bs-parent="##faqAccordion">
                                    <div class="accordion-body small text-muted">
                                        Sign in to your account and click <strong>Popular</strong> in the top navigation bar to view posts ranked by comment count, as well as Popular by Category, Monthly Top, and Latest tabs.
                                    </div>
                                </div>
                            </div>
                            <div class="accordion-item">
                                <h2 class="accordion-header">
                                    <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="##faq3">
                                        Can I comment on blog posts and like comments?
                                    </button>
                                </h2>
                                <div id="faq3" class="accordion-collapse collapse" data-bs-parent="##faqAccordion">
                                    <div class="accordion-body small text-muted">
                                        Yes! Open any blog post to leave a comment. Logged-in users can also like comments on blog detail pages.
                                    </div>
                                </div>
                            </div>
                            <div class="accordion-item">
                                <h2 class="accordion-header">
                                    <button class="accordion-button collapsed" type="button" data-bs-toggle="collapse" data-bs-target="##faq4">
                                        How do I create an account?
                                    </button>
                                </h2>
                                <div id="faq4" class="accordion-collapse collapse" data-bs-parent="##faqAccordion">
                                    <div class="accordion-body small text-muted">
                                        Click <strong>Login</strong> in the top navigation bar and choose <strong>Sign-up</strong> to register a new account.
                                    </div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <div class="col-12 col-lg-5">
                <div class="card border-0 shadow-sm">
                    <div class="card-header bg-primary text-white fw-semibold py-3">
                        <i class="bi bi-chat-dots me-2"></i>Ask a Question
                    </div>
                    <div class="card-body">
                        <cfif NOT prc.isLoggedIn>
                            <p class="small text-muted mb-3">
                                Have a specific question about our blog posts or categories? Please log in to continue.
                            </p>
                            <a href="#event.buildLink('main.login')#" class="btn btn-primary w-100 fw-semibold">
                                <i class="bi bi-box-arrow-in-right me-1"></i>Login to Ask a Question
                            </a>
                        <cfelse>
                            <p class="small text-muted mb-3">
                                Ask any question below and get a helpful answer based on our blog posts and topics.
                            </p>
                            <form id="faqAskForm">
                                <div class="mb-3">
                                    <label for="faqQuestionInput" class="form-label fw-semibold">Your Question</label>
                                    <textarea id="faqQuestionInput" name="question" rows="3" class="form-control" placeholder="e.g., Which posts cover ColdFusion or Python?" required></textarea>
                                </div>
                                <button type="submit" id="faqAskBtn" class="btn btn-primary w-100 fw-semibold">
                                    <span class="btn-label"><i class="bi bi-send me-1"></i>Ask AI</span>
                                    <span class="btn-spinner d-none"><span class="spinner-border spinner-border-sm me-1" role="status" aria-hidden="true"></span>Processing...</span>
                                </button>
                            </form>

                            <div id="faqAlertBox" class="d-none mt-3"></div>
                            <div id="faqAnswerCard" class="d-none mt-3 p-3 rounded border bg-light">
                                <div class="small fw-semibold text-primary mb-1"><i class="bi bi-stars me-1"></i>Answer:</div>
                                <div id="faqAnswerText" class="small mb-0" style="white-space: pre-wrap;"></div>
                            </div>
                        </cfif>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <cfif prc.isLoggedIn>
        <script>
            (function () {
                const askUrl = '#encodeForJavaScript(event.buildLink("main.faq_ask"))#';
                const form = document.getElementById('faqAskForm');
                const btn = document.getElementById('faqAskBtn');
                const input = document.getElementById('faqQuestionInput');
                const alertBox = document.getElementById('faqAlertBox');
                const answerCard = document.getElementById('faqAnswerCard');
                const answerText = document.getElementById('faqAnswerText');

                function setLoading(loading) {
                    btn.disabled = loading;
                    btn.querySelector('.btn-label').classList.toggle('d-none', loading);
                    btn.querySelector('.btn-spinner').classList.toggle('d-none', !loading);
                }

                form.addEventListener('submit', async function (e) {
                    e.preventDefault();
                    alertBox.className = 'd-none mt-3';
                    answerCard.classList.add('d-none');
                    setLoading(true);

                    try {
                        const params = new URLSearchParams();
                        params.set('question', input.value.trim());
                        const res = await fetch(askUrl, {
                            method: 'POST',
                            headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                            body: params.toString()
                        });
                        const data = await res.json();
                        if (data.success) {
                            answerText.textContent = data.answer || '';
                            answerCard.classList.remove('d-none');
                        } else {
                            alertBox.className = 'alert alert-danger mt-3 mb-0';
                            alertBox.textContent = data.error || 'Unable to answer right now. Please try again.';
                        }
                    } catch (err) {
                        alertBox.className = 'alert alert-danger mt-3 mb-0';
                        alertBox.textContent = 'Unable to reach the server right now. Please try again.';
                    } finally {
                        setLoading(false);
                    }
                });
            })();
        </script>
    </cfif>
</cfoutput>
