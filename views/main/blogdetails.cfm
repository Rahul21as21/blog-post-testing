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

        <section id="post-quiz-section" class="card border-0 shadow-sm mb-5">
            <div class="card-header bg-white py-3 d-flex flex-wrap align-items-center justify-content-between gap-2">
                <div class="d-flex align-items-center gap-2">
                    <i class="bi bi-lightning-charge-fill text-warning fs-5"></i>
                    <span class="fw-semibold">Post-to-Quiz Challenge</span>
                    <span class="badge bg-primary-subtle text-primary border">3 or 5 Questions &middot; Earn XP</span>
                </div>
                <div class="d-flex align-items-center gap-2">
                    <a href="#event.buildLink('main.leaderboard')#" class="btn btn-sm btn-outline-secondary">
                        <i class="bi bi-trophy me-1"></i>Leaderboard
                    </a>
                    <button type="button" id="startQuizBtn" class="btn btn-sm btn-primary fw-semibold"
                            data-postid="#encodeForHTMLAttribute(blog.id)#"
                            data-generate-url="#encodeForHTMLAttribute(event.buildLink('main.quiz_generate'))#"
                            data-submit-url="#encodeForHTMLAttribute(event.buildLink('main.quiz_submit'))#"
                            data-login-url="#encodeForHTMLAttribute(event.buildLink('main.login'))#">
                        <i class="bi bi-patch-question me-1"></i>Test Your Knowledge
                    </button>
                </div>
            </div>
            <div id="quizBody" class="card-body d-none">
                <div id="quizAlert" class="d-none"></div>
                <div id="quizQuestionsContainer"></div>
                <div id="quizActions" class="mt-3 d-none">
                    <button type="button" id="submitQuizBtn" class="btn btn-success fw-semibold px-4">
                        <i class="bi bi-check2-circle me-1"></i>Submit Quiz &amp; Claim XP
                    </button>
                </div>
            </div>
        </section>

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
                        <cfset cDisplayName = (structKeyExists(comment, "display_name") AND len(trim(comment.display_name))) ? trim(comment.display_name) : trim(comment.name) />
                        <cfset authorInitial = len(cDisplayName) ? uCase(left(cDisplayName, 1)) : "?" />
                        <cfset hasAuthorPhoto = structKeyExists(comment, "author_photo") AND len(trim(comment.author_photo)) />
                        <div class="card border-0 shadow-sm bg-light-subtle">
                            <div class="card-body p-3 p-md-4">
                                <div class="d-flex flex-wrap justify-content-between align-items-start gap-2 mb-2">
                                    <div class="d-flex align-items-start gap-3">
                                        <cfif hasAuthorPhoto>
                                            <cfset cPhotoSrc = left(trim(comment.author_photo), 5) EQ "data:" ? trim(comment.author_photo) : "data:image/jpeg;base64," & trim(comment.author_photo) />
                                            <img src="#cPhotoSrc#" alt="#encodeForHTMLAttribute(cDisplayName)#" class="rounded-circle flex-shrink-0" style="width: 40px; height: 40px; object-fit: cover;">
                                        <cfelse>
                                            <div class="rounded-circle bg-primary text-white d-flex align-items-center justify-content-center fw-bold flex-shrink-0" style="width: 40px; height: 40px;">
                                                #encodeForHTML(authorInitial)#
                                            </div>
                                        </cfif>
                                        <div>
                                            <h6 class="mb-1 fw-bold text-dark text-break">#encodeForHTML(cDisplayName)#</h6>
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
    <script>
        (function () {
            const startBtn = document.getElementById('startQuizBtn');
            const submitBtn = document.getElementById('submitQuizBtn');
            const quizBody = document.getElementById('quizBody');
            const quizAlert = document.getElementById('quizAlert');
            const quizContainer = document.getElementById('quizQuestionsContainer');
            const quizActions = document.getElementById('quizActions');
            if (!startBtn) return;

            function setQuizAlert(type, msg) {
                quizAlert.className = 'alert alert-' + type + ' mb-3';
                quizAlert.textContent = msg;
            }

            function renderQuestions(questions, isLoggedIn, attempt) {
                quizContainer.innerHTML = '';
                questions.forEach(function (q, idx) {
                    const card = document.createElement('div');
                    card.className = 'p-3 border rounded mb-3 bg-light quiz-question-card';
                    card.dataset.qIndex = String(idx);

                    const titleRow = document.createElement('div');
                    titleRow.className = 'd-flex flex-wrap align-items-center justify-content-between gap-2 mb-2';

                    const title = document.createElement('div');
                    title.className = 'fw-semibold';
                    title.textContent = (idx + 1) + '. ' + q.question;

                    const diff = (q.difficulty || 'Medium');
                    const diffBadge = document.createElement('span');
                    let badgeClass = 'bg-warning text-dark';
                    if (diff === 'Easy') badgeClass = 'bg-success';
                    else if (diff === 'Hard') badgeClass = 'bg-danger';
                    else if (diff === 'Extreme Hard') badgeClass = 'bg-dark';
                    diffBadge.className = 'badge ' + badgeClass;
                    diffBadge.textContent = diff;

                    titleRow.appendChild(title);
                    titleRow.appendChild(diffBadge);
                    card.appendChild(titleRow);

                    const optsWrap = document.createElement('div');
                    optsWrap.className = 'd-flex flex-column gap-2';
                    q.options.forEach(function (optText, optIdx) {
                        const label = document.createElement('label');
                        label.className = 'form-check d-flex align-items-center gap-2 p-2 rounded border bg-white mb-0';
                        label.style.cursor = 'pointer';

                        const radio = document.createElement('input');
                        radio.type = 'radio';
                        radio.className = 'form-check-input mt-0';
                        radio.name = 'quiz_q_' + idx;
                        radio.value = String(optIdx);
                        if (attempt && attempt.completed) {
                            radio.disabled = true;
                        }

                        const span = document.createElement('span');
                        span.className = 'small';
                        span.textContent = optText;

                        label.appendChild(radio);
                        label.appendChild(span);
                        optsWrap.appendChild(label);
                    });
                    card.appendChild(optsWrap);

                    const feedback = document.createElement('div');
                    feedback.className = 'quiz-feedback small mt-2 d-none';
                    card.appendChild(feedback);

                    quizContainer.appendChild(card);
                });

                if (attempt && attempt.completed) {
                    setQuizAlert('info', 'You already completed this quiz! Score: ' + attempt.score + '/' + attempt.total + ' (' + attempt.xpEarned + ' XP earned).');
                    quizActions.classList.add('d-none');
                } else if (!isLoggedIn) {
                    setQuizAlert('warning', 'Log in to submit your answers and claim XP on the Top Learners Leaderboard.');
                    quizActions.classList.add('d-none');
                } else {
                    quizAlert.className = 'd-none';
                    quizActions.classList.remove('d-none');
                }
            }

            startBtn.addEventListener('click', async function () {
                const postid = startBtn.dataset.postid;
                const genUrl = startBtn.dataset.generateUrl;
                startBtn.disabled = true;
                startBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-1"></span>Loading Quiz...';
                quizBody.classList.remove('d-none');

                try {
                    const res = await fetch(genUrl + (genUrl.indexOf('?') >= 0 ? '&' : '?') + 'postid=' + encodeURIComponent(postid));
                    const data = await res.json();
                    if (!data.success) {
                        setQuizAlert('danger', data.error || 'Unable to load quiz right now.');
                    } else {
                        renderQuestions(data.questions || [], !!data.isLoggedIn, data.attempt || null);
                    }
                } catch (e) {
                    setQuizAlert('danger', 'Unable to load quiz right now. Please try again.');
                } finally {
                    startBtn.disabled = false;
                    startBtn.innerHTML = '<i class="bi bi-patch-question me-1"></i>Test Your Knowledge';
                }
            });

            if (submitBtn) {
                submitBtn.addEventListener('click', async function () {
                    const postid = startBtn.dataset.postid;
                    const submitUrl = startBtn.dataset.submitUrl;
                    const cards = quizContainer.querySelectorAll('.quiz-question-card');
                    const formData = new URLSearchParams();
                    formData.append('postid', postid);

                    for (let i = 0; i < cards.length; i++) {
                        const checked = cards[i].querySelector('input[type="radio"]:checked');
                        if (!checked) {
                            setQuizAlert('warning', 'Please select an answer for all ' + cards.length + ' questions before submitting.');
                            return;
                        }
                        formData.append('a' + i, checked.value);
                    }

                    submitBtn.disabled = true;
                    try {
                        const res = await fetch(submitUrl, {
                            method: 'POST',
                            headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                            body: formData.toString()
                        });
                        const data = await res.json();
                        if (!data.success) {
                            setQuizAlert('warning', data.error || 'Could not submit quiz.');
                            return;
                        }

                        (data.results || []).forEach(function (r, idx) {
                            const card = cards[idx];
                            if (!card) return;
                            card.querySelectorAll('input[type="radio"]').forEach(function (inp) { inp.disabled = true; });
                            const fb = card.querySelector('.quiz-feedback');
                            fb.classList.remove('d-none');
                            fb.className = 'quiz-feedback small mt-2 fw-semibold ' + (r.isCorrect ? 'text-success' : 'text-danger');
                            fb.textContent = (r.isCorrect ? 'Correct! ' : 'Incorrect. ') + (r.explanation || '');
                        });

                        setQuizAlert('success', 'Score: ' + data.score + '/' + data.total + ' — Earned +' + data.xpEarned + ' XP! (Your Total XP: ' + data.totalUserXp + ')');
                        quizActions.classList.add('d-none');
                    } catch (e) {
                        setQuizAlert('danger', 'Unable to submit quiz right now. Please try again.');
                    } finally {
                        submitBtn.disabled = false;
                    }
                });
            }
        })();
    </script>
    </cfif>
</cfoutput>
