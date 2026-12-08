<cfoutput>
<!doctype html>
<html lang="en">
<head>
	<!--- Metatags --->
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
	<meta name="description" content="ColdBox Application Template">
    <meta name="author" content="Ortus Solutions, Corp">

	<!---Base URL --->
	<base href="#event.getHTMLBaseURL()#" />

	<!---
		CSS
		- Bootstrap
		- Alpine.js
	--->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.7/dist/css/bootstrap.min.css" rel="stylesheet" integrity="sha384-LN+7fdVzj6u52u30Kp6M/trliBMCMKTyK833zpbD+pXdCLuTusPj697FH4R/5mcr" crossorigin="anonymous">
	<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.8.1/font/bootstrap-icons.css">
	<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.7.2/css/all.min.css">
	<link rel="stylesheet" href="assets/css/select2.min.css" />
	<link rel="stylesheet" href="assets/css/style.css?v=16">

	<style>
		.text-blue { color:##379BC1; }
	</style>

	<!--- Title --->
	<title>Blog Post</title>
</head>
<body>
	<!---Top NavBar --->
	<header>
		<nav class="navbar navbar-expand-lg navbar-dark admin-navbar fixed-top pt-4 pb-4 mb-5">
			<div class="container-fluid">
				<!---Brand --->
				<div class="me-5">
					<a class="navbar-brand ms-5 me-5" href="#event.buildLink( 'admin.admin_home' )#">
						<strong>Blog Post</strong>
					</a>
				</div>

				<!--- Mobile Toggler --->
				<button
					class="navbar-toggler"
					type="button"
					data-bs-toggle="collapse"
					data-bs-target="##navbarSupportedContent"
					aria-controls="navbarSupportedContent"
					aria-expanded="false"
					aria-label="Toggle navigation"
				>
					<span class="navbar-toggler-icon"></span>
				</button>

				<div class="collapse navbar-collapse" id="navbarSupportedContent">

					<!---Search --->
					<div class="ms-lg-3 me-lg-3 text-center my-2 my-lg-0">
						<ul class="navbar-nav mb-2 mb-lg-0 search">
							<form class="d-flex" role="search" method="get" action="#event.buildLink('post.post_list')#">
								<input class="form-control me-2" type="search" name="search" value="#encodeForHTMLAttribute( rc.keyExists('search') ? rc.search : '' )#" placeholder="Search" aria-label="Search"/>
								<button class="btn btn-light fw-semibold" type="submit">Search</button>
							</form>
						</ul>
					</div>

					<div class="ms-lg-2 me-lg-2 my-2 my-lg-0 d-flex align-items-center gap-2 flex-wrap flex-lg-nowrap">
					    <a class="bg text-white btn btn-white text-nowrap" href="#event.buildLink('main.home')#">Blogs</a>
					    <a class="bg text-white btn btn-white text-nowrap" href="#event.buildLink('main.popular')#">Popular</a>
					    <a class="bg text-white btn btn-white text-nowrap" href="#event.buildLink('main.leaderboard')#">Leaderboard</a>
					    <a class="bg text-white btn btn-white text-nowrap" href="#event.buildLink('post.addedit_post')#">Create a Post</a>
				    </div>

					<div class="adminlogin ms-lg-auto me-lg-3 d-flex align-items-center gap-2">
						<cfif NOT structKeyExists(session, "user")>
							<form method="post">
                                <button class="btn btn-info" name="login">Login</button>
                            </form>
						<cfelse>
							<div class="dropdown">
								<button class="btn btn-light text-dark dropdown-toggle d-inline-flex align-items-center gap-1" type="button" id="profileDropdown" data-bs-toggle="dropdown" aria-expanded="false">
									<cfif structKeyExists(session, "profilePhoto") AND len(trim(session.profilePhoto))>
										<cfset local.navPhotoSrc = left(trim(session.profilePhoto), 5) EQ "data:" ? trim(session.profilePhoto) : "data:image/jpeg;base64," & trim(session.profilePhoto) />
										<img src="#local.navPhotoSrc#" alt="Profile" class="rounded-circle" style="width: 24px; height: 24px; object-fit: cover;">
									<cfelse>
										<i class="bi bi-person-circle text-primary me-1"></i>
									</cfif>
									<cfset local.navDisplayName = (structKeyExists(session, "nickname") AND len(trim(session.nickname))) ? session.nickname : (session.keyExists("username") ? session.username : session.user) />
									<span class="fw-semibold">#encodeForHTML( local.navDisplayName )#</span>
								</button>
								<ul class="dropdown-menu dropdown-menu-end shadow-lg border-0 p-2" aria-labelledby="profileDropdown" style="z-index: 1040;">
									<li><a class="dropdown-item rounded-2 py-2" href="#event.buildLink('main.leaderboard')#"><i class="bi bi-trophy text-warning me-2"></i>View Leaderboard</a></li>
									<li><hr class="dropdown-divider my-1"></li>
									<li><a class="dropdown-item rounded-2 py-2" href="#event.buildLink('main.home')###profileModal"><i class="bi bi-pencil text-primary me-2"></i>Edit Profile</a></li>
									<li><a class="dropdown-item rounded-2 py-2" href="#event.buildLink('main.home')###achievementsModal"><i class="bi bi-award-fill text-warning me-2"></i>Achievements & Streaks</a></li>
									<li><hr class="dropdown-divider my-1"></li>
									<li>
										<form method="post" class="m-0">
											<button type="submit" name="logout" class="dropdown-item rounded-2 py-2 text-danger w-100 text-start">
												<i class="bi bi-box-arrow-right me-2"></i>Logout
											</button>
										</form>
									</li>
								</ul>
							</div>
							<form method="post">
                                <button class="btn btn-danger" name="logout">Logout</button>
                            </form>
						</cfif>
						<!--- <a href="#event.buildLink('main.login')#" class="btn btn-info">Login</a>
						<a href="#event.buildLink('main.login')#" class="btn btn-danger">Logout</a> --->
                        <cfif structKeyExists(form, "logout")>
                            <cfset structDelete(session, "user") />
                            <cfset structDelete(session, "userId") />
                            <cfset structDelete(session, "username") />
                            <cfset structDelete(session, "nickname") />
                            <cfset structDelete(session, "profilePhoto") />
                            <cflocation url="#event.buildLink("main.login")#" addtoken="false" />
						<cfelseif structKeyExists(form, "login")>
							<cflocation url="#event.buildLink("main.login")#" addtoken="false" />
                        </cfif>
				    </div>
				</div>
			</div>
		</nav>
	</header>
    <div class="container-fluid">
		<cfset currentpage = rc.event />
        <div class="row">
            <div class="col-12 col-md-3 col-lg-2 sidebar">
                <ul class="nav side flex-row flex-md-column flex-wrap justify-content-around justify-content-md-start">
                    <li class="nav-item">
                        <a class="nav-link d-flex align-items-center #currentpage contains 'admin.admin_home' ? 'active' : ''#" aria-current="page" href="#event.buildLink("admin.admin_home")#">
                            <img src="assets/images/3d-calendar.png" width="20" height="20" class="me-2">
                            Overview</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link d-flex align-items-center #currentpage contains 'post.post_list' ? 'active' : ''#" href="#event.buildLink('post.post_list')#">
                            <img src="assets/images/list.png" width="20" height="20" class="me-2">
                            Post</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link d-flex align-items-center #currentpage contains 'post.draft_list' ? 'active' : ''#" href="#event.buildLink('post.draft_list')#">
                            <span class="d-inline-flex align-items-center justify-content-center me-2" style="width: 20px; height: 20px; overflow: visible;">
                                <img src="assets/images/draft.png" width="22" height="22" style="width: 22px; height: 22px; max-width: none; object-fit: contain;" alt="Drafts">
                            </span>
                            Drafts</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link d-flex align-items-center #currentpage contains 'category.category_list' ? 'active' : ''#" href="#event.buildLink('category.category_list')#">
                             <img src="assets/images/application.png" width="20" height="20" class="me-2">
                            Categories</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link d-flex align-items-center #currentpage contains 'admin.ai_writer' ? 'active' : ''#" href="#event.buildLink('admin.ai_writer')#">
                            <span class="d-inline-flex align-items-center justify-content-center me-2" style="width: 20px; height: 20px; overflow: visible;">
                                <img src="assets/images/ai_image (1).png" width="34" height="34" style="width: 34px; height: 34px; max-width: none; object-fit: contain;">
                            </span>
                            AI Blog Writer</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link d-flex align-items-center #currentpage contains 'admin.faq_questions' ? 'active' : ''#" href="#event.buildLink('admin.faq_questions')#">
                            <span class="d-inline-flex align-items-center justify-content-center me-2" style="width: 20px; height: 20px; overflow: visible;">
                                <img src="assets/images/faq.png" width="30" height="30" style="width: 30px; height: 30px; max-width: none; object-fit: contain;">
                            </span>
                            FAQ Questions</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link d-flex align-items-center" href="#event.buildLink('main.faq')#">
                            <span class="d-inline-flex align-items-center justify-content-center me-2" style="width: 20px; height: 20px; overflow: visible;">
                                <img src="assets/images/Firefly_RemoveBackground.png" width="34" height="34" style="width: 34px; height: 34px; max-width: none; object-fit: contain;">
                            </span>
                            FAQ / Help Center</a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link d-flex align-items-center #currentpage contains 'main.leaderboard' ? 'active' : ''#" href="#event.buildLink('main.leaderboard')#">
                            <i class="bi bi-trophy me-2"></i>
                            Leaderboard
                        </a>
                    </li>
                </ul>
            </div>
            <div class="col-12 col-md-9 col-lg-10 pt-md-5 viewdata">
               <main class="flex-shrink-0 pt-3 pt-md-4">
                    #view()#
					<footer class="footer">
						<div class="container-fluid px-4 px-lg-5">
							<div class="row gy-4 gx-md-5 align-items-start">
								<div class="col-md-5">
									<h5 class="fw-bold mb-3">Blog Post Admin</h5>
									<p class="small mb-0" style="max-width: 340px;">
										Manage your blog posts, categories, and reader comments from one place.
									</p>
								</div>
								<div class="col-6 col-md-4">
									<h6 class="text-uppercase fw-semibold small mb-3">Admin Links</h6>
									<ul class="list-unstyled small mb-0 d-flex flex-column gap-2">
										<li><a href="#event.buildLink('admin.admin_home')#"><i class="bi bi-chevron-right me-2"></i>Overview</a></li>
										<li><a href="#event.buildLink('post.post_list')#"><i class="bi bi-chevron-right me-2"></i>Posts</a></li>
										<li><a href="#event.buildLink('post.draft_list')#"><i class="bi bi-chevron-right me-2"></i>Drafts</a></li>
										<li><a href="#event.buildLink('category.category_list')#"><i class="bi bi-chevron-right me-2"></i>Categories</a></li>
										<li><a href="#event.buildLink('main.home')#"><i class="bi bi-chevron-right me-2"></i>View Blogs</a></li>
									</ul>
								</div>
								<div class="col-6 col-md-3">
									<h6 class="text-uppercase fw-semibold small mb-3">Follow Us</h6>
									<div class="d-flex flex-wrap align-items-center gap-2">
										<a href="" class="footer-social-btn" aria-label="Facebook"><i class="fa-brands fa-facebook-f"></i></a>
										<a href="" class="footer-social-btn" aria-label="Instagram"><i class="fa-brands fa-instagram"></i></a>
										<a href="" class="footer-social-btn" aria-label="X"><i class="fa-brands fa-x-twitter"></i></a>
										<a href="" class="footer-social-btn" aria-label="WhatsApp"><i class="fa-brands fa-whatsapp"></i></a>
									</div>
								</div>
							</div>
							<div class="footer-bottom d-flex flex-column flex-sm-row justify-content-between align-items-center gap-2 small">
								<span>&copy; 2025 Blog Post. All rights reserved.</span>
								<span>Created By Rahul</span>
							</div>
						</div>
					</footer>
                </main>
            </div>
        </div>
    </div>

    <!--- <script src="https://cdn.jsdelivr.net/npm/@popperjs/core@2.11.6/dist/umd/popper.min.js" integrity="sha384-oBqDVmMz9ATKxIep9tiCxS/Z9fNfEXiDAYTujMAeBAsjFuCZSmKbSSUnQlmh/jp3" crossorigin="anonymous"></script> --->
	<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.7/dist/js/bootstrap.bundle.min.js" integrity="sha384-ndDqU0Gzau9qJ1lfW4pNLlhNTkCfHzAVBReH9diLvGRem5+R9g2FzA8ZGN954O5Q" crossorigin="anonymous"></script>
	<!--- <script defer src="https://unpkg.com/alpinejs@3.x.x/dist/cdn.min.js"></script>
	<script src="https://cdnjs.cloudflare.com/ajax/libs/jquery/3.7.1/jquery.min.js"></script> --->
	<script src="assets/js/jquery.min.js"></script>
	<script src="assets/js/select2.min.js"></script>
	<script src="assets/js/jquery.validate.min.js"></script>
	<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
	<script src="assets/js/style.js?v=5"></script>
	<cfif structKeyExists(session, "flashMessage") AND isStruct(session.flashMessage)>
		<cfset flashMsg = duplicate(session.flashMessage) />
		<cfset structDelete(session, "flashMessage") />
		<script>
			document.addEventListener("DOMContentLoaded", function(){
				var type = "#encodeForJavaScript(flashMsg.type)#";
				var title = "#encodeForJavaScript(flashMsg.title)#";
				var text = "#encodeForJavaScript(flashMsg.text)#";
				if (type === "warning" || type === "error") {
					window.showModernAlert(type, title, text);
				} else {
					window.showModernToast(type, text);
				}
			});
		</script>
	</cfif>
    <script>
        $(document).ready(function(){
            $(".nav-link").click(function(){
                
            })
        })
    </script>
    <style>
        header, header .navbar { overflow: visible !important; z-index: 1030 !important; }
    </style>
</body>
</html>
</cfoutput>