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
	<cfset isAdminNav = structKeyExists(session, "user") AND session.user EQ "admin" />
	<header>
		<nav class="navbar navbar-expand-lg navbar-dark #isAdminNav ? 'admin-navbar' : 'bg-primary'# fixed-top pt-4 pb-4 mb-5">
			<div class="container-fluid">
				<!---Brand --->
				<div class="me-lg-3">
					<cfif structKeyExists(session, "user") AND session.user == 'admin'>
						<a class="navbar-brand ms-2 ms-lg-4 me-2 me-lg-3" href="#event.buildLink( 'admin.admin_home' )#">
							<strong>Blog Post</strong>
						</a>
					<cfelse>
						<a class="navbar-brand ms-2 ms-lg-4 me-2 me-lg-3" href="#event.buildLink( 'main.home' )#">
							<strong>Blog Post</strong>
						</a>
					</cfif>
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
							<form class="d-flex" role="search" method="get" action="#event.buildLink('main.home')#">
								<input class="form-control me-2" type="search" name="search" value="#encodeForHTMLAttribute( rc.keyExists('search') ? rc.search : '' )#" placeholder="Search" aria-label="Search"/>
								<button class="btn btn-light fw-semibold" type="submit">Search</button>
							</form>
						</ul>
					</div>

					<div class="ms-lg-2 me-lg-2 my-2 my-lg-0 d-flex align-items-center gap-2 flex-nowrap">
					    <a class="bg text-white btn btn-white text-nowrap" href="#event.buildLink('main.home')#">Blogs</a>
						<cfif structKeyExists(session, "user")>
					    	<a class="bg text-white btn btn-white text-nowrap" href="#event.buildLink('main.popular')#">Popular</a>
						</cfif>
						<a class="bg text-white btn btn-white text-nowrap" href="#event.buildLink('main.faq')#">FAQ</a>
						<a class="bg text-white btn btn-white text-nowrap" href="#event.buildLink('main.leaderboard')#">Leaderboard</a>
						<cfif isAdminNav>
					    	<a class="bg text-white btn btn-white text-nowrap" href="#event.buildLink('post.addedit_post')#">Create a Post</a>
						</cfif>
				    </div>

					<div class="login ms-lg-auto me-lg-3 my-2 my-lg-0 d-flex align-items-center gap-2 flex-wrap">
						<cfif NOT structKeyExists(session, "user")>
							<form method="post">
                                <button class="btn btn-info" name="login">Login</button>
                            </form>
						<cfelse>
							<span class="badge bg-light text-dark d-inline-flex align-items-center gap-2 px-2 py-2 shadow-sm">
								<i class="bi bi-person-circle text-primary"></i>
								<span class="fw-semibold">#encodeForHTML( session.keyExists("username") ? session.username : session.user )#</span>
								<span class="badge bg-warning text-dark">
									<i class="bi bi-fire me-1"></i>#session.keyExists("loginStreak") ? val(session.loginStreak) : 1#d
								</span>
							</span>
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
                            <cflocation url="#event.buildLink("main.login")#" addtoken="false" />
						<cfelseif structKeyExists(form, "login")>
							<cflocation url="#event.buildLink("main.login")#" addtoken="false" />
                        </cfif>
				    </div>
				</div>
			</div>
		</nav>
	</header>

	<!---Container And Views --->
	<main class="flex-shrink-0 mt-5 pt-2">
		#view()#
	</main>

	<footer class="footer">
        <div class="container px-3 px-md-4">
            <div class="row gy-4 gx-md-5 align-items-start">
                <div class="col-md-5">
                    <h5 class="fw-bold mb-3">Blog Post</h5>
                    <p class="small mb-0" style="max-width: 340px;">
                        Explore articles, browse by categories and monthly archives, and join the conversation in the comments.
                    </p>
                </div>
                <div class="col-6 col-md-4">
                    <h6 class="text-uppercase fw-semibold small mb-3">Quick Links</h6>
                    <ul class="list-unstyled small mb-0 d-flex flex-column gap-2">
                        <li><a href="#event.buildLink('main.home')#"><i class="bi bi-chevron-right me-2"></i>Blogs</a></li>
                        <cfif structKeyExists(session, "user") AND session.user == 'admin'>
                            <li><a href="#event.buildLink('admin.admin_home')#"><i class="bi bi-chevron-right me-2"></i>Admin Overview</a></li>
                        <cfelse>
                            <li><a href="#event.buildLink('main.login')#"><i class="bi bi-chevron-right me-2"></i>Login</a></li>
                            <li><a href="#event.buildLink('main.sign_up')#"><i class="bi bi-chevron-right me-2"></i>Sign Up</a></li>
                        </cfif>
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
</body>
</html>
</cfoutput>