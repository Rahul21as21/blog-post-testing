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
	<!-- Google Font for outstanding profile name -->
	<link href="https://fonts.googleapis.com/css2?family=Playfair+Display:wght@400;500;600;700&family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">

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
							<!-- Profile Modal Trigger -->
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
								<ul class="dropdown-menu dropdown-menu-end profile-dropdown-menu shadow-lg border-0 p-2" aria-labelledby="profileDropdown">
									<li><a class="dropdown-item rounded-2 py-2" href="#event.buildLink('main.leaderboard')#"><i class="bi bi-trophy text-warning me-2"></i>View Leaderboard</a></li>
									<li><hr class="dropdown-divider my-1"></li>
									<li><a class="dropdown-item rounded-2 py-2" href="##" data-bs-toggle="modal" data-bs-target="##profileModal"><i class="bi bi-pencil text-primary me-2"></i>Edit Profile</a></li>
									<li><a class="dropdown-item rounded-2 py-2" href="##" data-bs-toggle="modal" data-bs-target="##achievementsModal"><i class="bi bi-award-fill text-warning me-2"></i>Achievements & Streaks</a></li>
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

	<cfif structKeyExists(session, "user")>
		<!-- Profile Modal - Outstanding Design with Achievement System -->
		<div class="modal fade" id="profileModal" tabindex="-1" aria-labelledby="profileModalLabel" aria-hidden="true">
			<div class="modal-dialog modal-xl modal-dialog-centered modal-dialog-scrollable">
				<div class="modal-content shadow-lg border-0" style="border-radius: 20px; overflow: hidden;">
					<!-- Gradient Header -->
					<div class="modal-header bg-gradient-primary text-white border-0 p-4" style="background: linear-gradient(135deg, ##0d6efd 0%, ##0f766e 100%); border-radius: 20px 20px 0 0;">
						<h4 class="modal-title fw-bold mb-0" id="profileModalLabel">
							<i class="bi bi-person-badge-fill me-2"></i>My Profile
						</h4>
						<button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close" style="filter: invert(1);"></button>
					</div>

					<div class="modal-body p-4">
						<form id="profileForm" enctype="multipart/form-data">
							<input type="hidden" name="userId" value="#session.userId#">

							<!-- OUTSTANDING PROFILE HEADER SECTION -->
							<div class="profile-header-section text-center mb-4" style="position: relative;">
								<!-- Decorative background circles -->
								<div class="profile-bg-decoration" style="
									position: absolute;
									top: -50px;
									right: -50px;
									width: 150px;
									height: 150px;
									border-radius: 50%;
									background: linear-gradient(135deg, rgba(102, 126, 234, 0.15), rgba(118, 75, 162, 0.15));
									z-index: 0;
								"></div>
								<div class="profile-bg-decoration" style="
									position: absolute;
									bottom: -30px;
									left: -30px;
									width: 100px;
									height: 100px;
									border-radius: 50%;
									background: linear-gradient(135deg, rgba(255, 215, 0, 0.1), rgba(255, 165, 0, 0.1));
									z-index: 0;
								"></div>

								<!-- Profile Photo Upload Area -->
								<div class="profile-photo-wrapper mb-3 d-flex flex-column align-items-center" style="position: relative; z-index: 1;">
									<div id="profilePhotoPreview" class="profile-photo-circle mx-auto" style="
										width: 130px;
										height: 130px;
										border-radius: 50%;
										border: 4px solid white;
										box-shadow: 0 10px 30px rgba(102, 126, 234, 0.3), 0 0 0 4px rgba(102, 126, 234, 0.2);
										background: linear-gradient(135deg, ##667eea 0%, ##764ba2 100%);
										display: flex;
										align-items: center;
										justify-content: center;
										overflow: hidden;
										position: relative;
										transition: transform 0.3s ease, box-shadow 0.3s ease;
										cursor: pointer;
									" onmouseover="this.style.transform='scale(1.05)'; this.style.boxShadow='0 15px 40px rgba(102, 126, 234, 0.4), 0 0 0 6px rgba(102, 126, 234, 0.3)'" onmouseout="this.style.transform='scale(1)'; this.style.boxShadow='0 10px 30px rgba(102, 126, 234, 0.3), 0 0 0 4px rgba(102, 126, 234, 0.2)'">
										<cfif structKeyExists(session, 'profilePhoto') AND len(trim(session.profilePhoto))>
											<cfset local.modalPhotoSrc = left(trim(session.profilePhoto), 5) EQ "data:" ? trim(session.profilePhoto) : "data:image/jpeg;base64," & trim(session.profilePhoto) />
											<img id="currentProfileImg" src="#local.modalPhotoSrc#" alt="Profile" style="width: 100%; height: 100%; object-fit: cover;">
										<cfelse>
											<i class="bi bi-person-fill" style="font-size: 4rem; color: rgba(255,255,255,0.8);"></i>
										</cfif>
										<!-- Upload overlay -->
										<div class="photo-upload-overlay" style="
											position: absolute;
											inset: 0;
											background: rgba(102, 126, 234, 0.9);
											display: flex;
											align-items: center;
											justify-content: center;
											opacity: 0;
											transition: opacity 0.3s ease;
											border-radius: 50%;
										">
											<i class="bi bi-camera-fill" style="font-size: 2rem; color: white;"></i>
										</div>
									</div>
									<input type="file" id="profilePhotoInput" name="profilePhoto" accept="image/*" class="d-none" onchange="previewProfilePhoto(this)">
									<small class="form-text text-muted mt-2 d-block">Click photo to change • Max 2MB • JPG/PNG</small>
								</div>

								<!-- Name Display with Unique Font -->
								<div class="profile-name-section mt-3" style="position: relative; z-index: 1;">
									<h2 id="displayName" class="mb-1" style="
										font-family: 'Playfair Display', 'Georgia', serif;
										font-size: 2.2rem;
										font-weight: 600;
										background: linear-gradient(135deg, ##667eea 0%, ##764ba2 100%);
										-webkit-background-clip: text;
										-webkit-text-fill-color: transparent;
										background-clip: text;
										text-fill-color: transparent;
										letter-spacing: -0.5px;
									">
										<cfoutput>#encodeForHTML( structKeyExists(session, 'nickname') AND len(session.nickname) ? session.nickname : session.username )#</cfoutput>
									</h2>
									<div class="d-flex align-items-center justify-content-center gap-2 flex-wrap mt-2">
										<cfif structKeyExists(session, 'user') AND session.user == 'admin'>
											<span class="badge bg-warning text-dark px-3 py-2" style="font-size: 0.85rem;">
												<i class="bi bi-shield-fill-check me-1"></i>Administrator
											</span>
										<cfelse>
											<span class="badge bg-primary px-3 py-2" style="font-size: 0.85rem;">
												<i class="bi bi-person-fill me-1"></i>Member
											</span>
										</cfif>
										<span class="badge bg-success px-3 py-2" style="font-size: 0.85rem;">
											<i class="bi bi-fire text-warning me-1"></i>#val(session.loginStreak)# Day Streak
										</span>
									</div>
								</div>
							</div>

							<!-- Divider -->
							<hr class="my-4" style="border: none; height: 2px; background: linear-gradient(90deg, transparent, ##667eea, transparent); border-radius: 2px;">

							<!-- Profile Details Form - Two Column Layout -->
							<div class="row g-4">
								<!-- Left Column - Basic Info -->
								<div class="col-md-7">
									<h5 class="fw-bold text-primary mb-3">
										<i class="bi bi-pencil-square me-2"></i>Profile Information
									</h5>

									<!-- Nickname -->
									<div class="mb-3">
										<label class="form-label fw-semibold small">Display Nickname <span class="text-danger">*</span></label>
										<div class="input-group">
											<span class="input-group-text bg-light border-end-0"><i class="bi bi-person-badge text-primary"></i></span>
											<input type="text" class="form-control border-start-0" name="nickname" id="nicknameInput"
											       value="<cfoutput>#encodeForHTML( structKeyExists(session, 'nickname') ? session.nickname : session.username )#</cfoutput>"
											       placeholder="Enter your display nickname" required
											       oninput="updateDisplayName(this.value)">
											<button type="button" class="btn btn-outline-secondary" onclick="removeNickname()" title="Remove nickname (use username)">
												<i class="bi bi-x-lg"></i>
											</button>
										</div>
										<small class="form-text text-muted">This name appears on leaderboards and comments. Leave empty to use your username.</small>
									</div>

									<!-- Bio -->
									<div class="mb-3">
										<label class="form-label fw-semibold small">Bio</label>
										<textarea class="form-control" name="bio" id="bioInput" rows="3" placeholder="Tell us about yourself..."><cfoutput>#encodeForHTML( structKeyExists(session, 'bio') ? session.bio : '' )#</cfoutput></textarea>
										<small class="form-text text-muted">Max 500 characters</small>
									</div>
								</div>

								<!-- Right Column - Location & Contact -->
								<div class="col-md-5">
									<h5 class="fw-bold text-primary mb-3">
										<i class="bi bi-geo-alt-fill me-2"></i>Location
									</h5>

									<!-- Address -->
									<div class="mb-3">
										<label class="form-label fw-semibold small">Address</label>
										<input type="text" class="form-control" name="address" id="addressInput"
										       value="<cfoutput>#encodeForHTML( structKeyExists(session, 'address') ? session.address : '' )#</cfoutput>"
										       placeholder="Street address, apartment, etc.">
									</div>

									<!-- State & Country Row -->
									<div class="row g-2">
										<div class="col-6">
											<label class="form-label fw-semibold small">State / Province</label>
											<input type="text" class="form-control" name="state" id="stateInput"
											       value="<cfoutput>#encodeForHTML( structKeyExists(session, 'state') ? session.state : '' )#</cfoutput>"
											       placeholder="State">
										</div>
										<div class="col-6">
											<label class="form-label fw-semibold small">Country</label>
											<select class="form-select" name="country" id="countryInput">
												<option value="">Select Country</option>
												<option value="United States" <cfif structKeyExists(session, 'country') AND session.country EQ 'United States'>selected</cfif>>United States</option>
												<option value="United Kingdom" <cfif structKeyExists(session, 'country') AND session.country EQ 'United Kingdom'>selected</cfif>>United Kingdom</option>
												<option value="Canada" <cfif structKeyExists(session, 'country') AND session.country EQ 'Canada'>selected</cfif>>Canada</option>
												<option value="Australia" <cfif structKeyExists(session, 'country') AND session.country EQ 'Australia'>selected</cfif>>Australia</option>
												<option value="Germany" <cfif structKeyExists(session, 'country') AND session.country EQ 'Germany'>selected</cfif>>Germany</option>
												<option value="France" <cfif structKeyExists(session, 'country') AND session.country EQ 'France'>selected</cfif>>France</option>
												<option value="India" <cfif structKeyExists(session, 'country') AND session.country EQ 'India'>selected</cfif>>India</option>
												<option value="Japan" <cfif structKeyExists(session, 'country') AND session.country EQ 'Japan'>selected</cfif>>Japan</option>
												<option value="Brazil" <cfif structKeyExists(session, 'country') AND session.country EQ 'Brazil'>selected</cfif>>Brazil</option>
												<option value="Other" <cfif structKeyExists(session, 'country') AND session.country EQ 'Other'>selected</cfif>>Other</option>
											</select>
										</div>
									</div>
								</div>
							</div>

							<!-- Stats Summary Cards -->
							<div class="row g-3 mt-4 pt-3 border-top">
								<div class="col-6 col-md-3">
									<div class="stat-card text-center p-3 bg-light rounded-3" style="border: 1px solid rgba(102, 126, 234, 0.1);">
										<div class="stat-icon text-primary mb-1"><i class="bi bi-trophy-fill" style="font-size: 1.5rem;"></i></div>
										<div class="stat-value fw-bold text-primary" style="font-size: 1.5rem;" id="statQuizzes">0</div>
										<div class="stat-label small text-muted">Quizzes</div>
									</div>
								</div>
								<div class="col-6 col-md-3">
									<div class="stat-card text-center p-3 bg-light rounded-3" style="border: 1px solid rgba(40, 167, 69, 0.1);">
										<div class="stat-icon text-success mb-1"><i class="bi bi-lightning-charge-fill" style="font-size: 1.5rem;"></i></div>
										<div class="stat-value fw-bold text-success" style="font-size: 1.5rem;" id="statXP">0</div>
										<div class="stat-label small text-muted">Total XP</div>
									</div>
								</div>
								<div class="col-6 col-md-3">
									<div class="stat-card text-center p-3 bg-light rounded-3" style="border: 1px solid rgba(255, 193, 7, 0.1);">
										<div class="stat-icon text-warning mb-1"><i class="bi bi-fire" style="font-size: 1.5rem;"></i></div>
										<div class="stat-value fw-bold text-warning" style="font-size: 1.5rem;" id="statStreak">#val(session.loginStreak)#</div>
										<div class="stat-label small text-muted">Day Streak</div>
									</div>
								</div>
								<div class="col-6 col-md-3">
									<div class="stat-card text-center p-3 bg-light rounded-3" style="border: 1px solid rgba(220, 53, 69, 0.1);">
										<div class="stat-icon text-danger mb-1"><i class="bi bi-gem" style="font-size: 1.5rem;"></i></div>
										<div class="stat-value fw-bold text-danger" style="font-size: 1.5rem;" id="statGems">0</div>
										<div class="stat-label small text-muted">Gems Earned</div>
									</div>
								</div>
							</div>

							<!-- Action Buttons -->
							<div class="row mt-4 pt-3 border-top">
								<div class="col-12 d-flex justify-content-end gap-2">
									<button type="button" class="btn btn-warning" data-bs-dismiss="modal">
										<i class="bi bi-x-circle me-1"></i>Cancel
									</button>
									<button type="submit" class="btn btn-primary px-4" style="background: linear-gradient(135deg, ##0d6efd 0%, ##0f766e 100%); border: none;">
										<i class="bi bi-check-circle-fill me-1"></i>Save Changes
									</button>
								</div>
							</div>
						</form>
					</div>
				</div>
			</div>
		</div>

		<!-- Achievements & Streaks Modal -->
		<div class="modal fade" id="achievementsModal" tabindex="-1" aria-labelledby="achievementsModalLabel" aria-hidden="true">
			<div class="modal-dialog modal-xl modal-dialog-centered modal-dialog-scrollable">
				<div class="modal-content shadow-lg border-0" style="border-radius: 20px; overflow: hidden;">
					<div class="modal-header bg-gradient-warning text-dark border-0 p-4" style="background: linear-gradient(135deg, ##ffd700 0%, ##ff8c00 100%); border-radius: 20px 20px 0 0;">
						<h4 class="modal-title fw-bold mb-0" id="achievementsModalLabel">
							<i class="bi bi-fire streak-3d-icon me-2"></i>Achievements & Streaks
						</h4>
						<div class="d-flex align-items-center gap-3 ms-auto">
							<div class="bg-white/20 backdrop-blur px-3 py-1 rounded-pill">
								<i class="bi bi-fire text-danger me-1"></i>
								<span class="fw-bold" id="totalGemsDisplay">0</span> <small>Streak Pts</small>
							</div>
							<button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
						</div>
					</div>
					<div class="modal-body p-4">
						<div class="alert alert-info border-0 mb-4" style="background: linear-gradient(135deg, rgba(102, 126, 234, 0.1), rgba(118, 75, 162, 0.1)); border-radius: 12px;">
							<div class="d-flex align-items-start gap-3">
								<div class="flex-shrink-0" style="width: 48px; height: 48px; border-radius: 12px; background: linear-gradient(135deg, ##667eea, ##764ba2); display: flex; align-items: center; justify-content: center;">
									<i class="bi bi-info-circle-fill text-white" style="font-size: 1.25rem;"></i>
								</div>
								<div>
									<strong>How it works:</strong> Log in daily to build your streak! Once you reach a milestone target, the <strong>Claim</strong> button unlocks so you can claim your Streak Points (<strong>1 Streak Pt = 2 XP</strong>). Each milestone can be claimed once.
								</div>
							</div>
						</div>

						<div id="achievementsList" class="row g-3">
							<!-- Achievements loaded via JS -->
						</div>
					</div>
				</div>
			</div>
		</div>

	</cfif>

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

	<!-- Profile Modal & Achievements JavaScript -->
	<cfif structKeyExists(session, "user")>
	<script>
	// Profile Photo Preview
	function previewProfilePhoto(input) {
		const preview = document.getElementById('currentProfileImg');
		const wrapper = document.getElementById('profilePhotoPreview');
		const overlay = wrapper.querySelector('.photo-upload-overlay');

		if (input.files && input.files[0]) {
			const reader = new FileReader();
			reader.onload = function(e) {
				if (preview.tagName === 'IMG') {
					preview.src = e.target.result;
				} else {
					// Replace icon with image
					preview.remove();
					const img = document.createElement('img');
					img.id = 'currentProfileImg';
					img.src = e.target.result;
					img.alt = 'Profile';
					img.style.cssText = 'width: 100%; height: 100%; object-fit: cover;';
					wrapper.prepend(img);
				}
				overlay.style.opacity = '0';
			};
			reader.readAsDataURL(input.files[0]);
		}
	}

	// Click on photo to trigger file input
	document.addEventListener('DOMContentLoaded', function() {
		const photoWrapper = document.getElementById('profilePhotoPreview');
		const fileInput = document.getElementById('profilePhotoInput');

		if (photoWrapper && fileInput) {
			photoWrapper.addEventListener('click', function() {
				fileInput.click();
			});

			// Show overlay on hover
			photoWrapper.addEventListener('mouseenter', function() {
				const overlay = this.querySelector('.photo-upload-overlay');
				if (overlay) overlay.style.opacity = '1';
			});

			photoWrapper.addEventListener('mouseleave', function() {
				const overlay = this.querySelector('.photo-upload-overlay');
				if (overlay) overlay.style.opacity = '0';
			});
		}

		// Load user stats
		loadUserStats();

		// Setup achievements modal
		const achievementsModal = document.getElementById('achievementsModal');
		if (achievementsModal) {
			achievementsModal.addEventListener('shown.bs.modal', loadAchievements);
		}
	});

	// Update display name in real-time
	function updateDisplayName(value) {
		const displayName = document.getElementById('displayName');
		const nicknameInput = document.getElementById('nicknameInput');
		if (displayName) {
			displayName.textContent = value || '<cfoutput>#encodeForJavaScript(session.username)#</cfoutput>';
		}
	}

	function removeNickname() {
		const nicknameInput = document.getElementById('nicknameInput');
		const displayName = document.getElementById('displayName');
		if (nicknameInput) {
			nicknameInput.value = '';
			updateDisplayName('');
		}
	}

	// Load user stats for profile modal
	async function loadUserStats() {
		try {
			const response = await fetch('<cfoutput>#event.buildLink("main.getUserStats")#</cfoutput>');
			const data = await response.json();
			if (data.success) {
				document.getElementById('statQuizzes').textContent = data.stats.quizzes_taken || 0;
				document.getElementById('statXP').textContent = (data.stats.total_xp || 0).toLocaleString();
				document.getElementById('statStreak').textContent = data.stats.current_streak || 0;
				document.getElementById('statGems').textContent = data.stats.total_gems || 0;
			}
		} catch (e) {
			console.log('Stats load failed, using defaults');
		}
	}

	// Load achievements
	async function loadAchievements() {
		const container = document.getElementById('achievementsList');
		const totalGemsEl = document.getElementById('totalGemsDisplay');
		if (!container) return;

		container.innerHTML = '<div class="col-12 text-center py-4"><div class="spinner-border text-warning" role="status"></div><p class="mt-2 text-muted">Loading achievements...</p></div>';

		try {
			const response = await fetch('<cfoutput>#event.buildLink("main.getAchievements")#</cfoutput>');
			const data = await response.json();

			if (data.success && data.achievements) {
				let totalGems = 0;
				let html = '';

				data.achievements.forEach(ach => {
					const progress = Math.min(100, Math.round((ach.current_progress / ach.target_value) * 100));
					const canClaim = ach.current_progress >= ach.target_value && !ach.is_claimed;
					const isClaimed = ach.is_claimed;
					const gemIcon = '<i class="bi bi-gem-fill text-warning me-1"></i>';

					if (isClaimed) totalGems += ach.gem_reward;

					html += `
						<div class="col-md-6 col-lg-4">
							<div class="achievement-card h-100 p-3 border rounded-4 ${isClaimed ? 'border-success' : (canClaim ? 'border-warning shadow-sm' : '')}"
								style="transition: all 0.3s ease; background: ${isClaimed ? 'linear-gradient(135deg, ##d1e7dd 0%, ##badbcc 100%)' : (canClaim ? 'linear-gradient(135deg, ##fffdf0 0%, ##fff8e1 100%)' : 'white')}; border-width: ${isClaimed || canClaim ? '2px' : '1px'}; border-color: ${isClaimed ? '##198754' : ''} !important;"
								onmouseover="this.style.transform='translateY(-4px)'; this.style.boxShadow='0 12px 30px rgba(0,0,0,0.1)'"
								onmouseout="this.style.transform='translateY(0)'; this.style.boxShadow='none'">
								<div class="d-flex align-items-start gap-3 mb-3">
									<div class="flex-shrink-0" style="width: 56px; height: 56px; border-radius: 16px; background: ${isClaimed ? 'linear-gradient(135deg, ##28a745, ##20c997)' : (canClaim ? 'linear-gradient(135deg, ##ffc107, ##ff8c00)' : 'linear-gradient(135deg, ##e9ecef, ##dee2e6)')}; display: flex; align-items: center; justify-content: center;">
										<i class="bi ${getAchievementIcon(ach.achievement_id)}" style="font-size: 1.5rem; color: ${isClaimed || canClaim ? 'white' : '##adb5bd'};"></i>
									</div>
									<div class="flex-grow-1 min-w-0">
										<h6 class="fw-bold mb-1 text-truncate" style="color: ${isClaimed ? '##1e7e34' : (canClaim ? '##856404' : '##212529')};">
											${ach.achievement_name}
											${isClaimed ? '<span class="badge bg-success ms-2" style="font-size: 0.65rem;"><i class="bi bi-check-lg me-1"></i>Claimed</span>' : (canClaim ? '<span class="badge bg-warning text-dark ms-2" style="font-size: 0.65rem;"><i class="bi bi-gem me-1"></i>Ready to Claim</span>' : '')}
										</h6>
										<p class="small text-muted mb-0">${ach.achievement_description}</p>
									</div>
								</div>

								<!-- Progress Bar -->
								<div class="mb-2">
									<div class="d-flex justify-content-between small mb-1">
										<span class="fw-semibold">${ach.current_progress} / ${ach.target_value}</span>
										<span class="${canClaim ? 'text-success fw-bold' : 'text-muted'}">${progress}%</span>
									</div>
									<div class="progress" style="height: 8px; border-radius: 4px; background: ${isClaimed ? '##d4edda' : (canClaim ? '##fff3cd' : '##e9ecef')};">
										<div class="progress-bar ${isClaimed ? 'bg-success' : (canClaim ? 'bg-warning' : 'bg-primary')}"
											role="progressbar"
											style="width: ${progress}%; border-radius: 4px; transition: width 0.5s ease;"
											aria-valuenow="${progress}" aria-valuemin="0" aria-valuemax="100"></div>
									</div>
								</div>

								<!-- Reward & Action -->
								<div class="d-flex justify-content-between align-items-center pt-2 border-top" style="border-color: ${isClaimed ? '##c3e6cb' : (canClaim ? '##ffeeba' : '##dee2e6')} !important;">
									<div class="d-flex align-items-center gap-1">
										${gemIcon}
										<span class="fw-bold text-warning" style="font-size: 1.1rem;">${ach.gem_reward}</span>
										<small class="text-muted">Streak Pts</small>
									</div>
									${!isClaimed ? `
										<button class="btn ${canClaim ? 'btn-warning text-dark' : 'btn-outline-secondary'}"
											${!canClaim ? 'disabled' : `onclick="claimAchievement('${ach.id}', ${ach.gem_reward})"`}
											style="font-size: 0.8rem; padding: 0.4rem 1rem; border-radius: 20px;">
											${canClaim ? '<i class="bi bi-gem me-1"></i>Claim' : 'Locked'}
										</button>
									` : `
										<span class="text-success fw-semibold small"><i class="bi bi-check-circle-fill me-1"></i>Claimed</span>
									`}
								</div>
							</div>
						</div>
					`;
				});

				container.innerHTML = html;
				if (totalGemsEl) totalGemsEl.textContent = totalGems.toLocaleString();
			} else {
				container.innerHTML = '<div class="col-12 text-center py-4 text-danger"><i class="bi bi-exclamation-triangle-fill me-2"></i>Failed to load achievements</div>';
			}
		} catch (e) {
			console.error('Achievements load error:', e);
			container.innerHTML = '<div class="col-12 text-center py-4 text-danger"><i class="bi bi-exclamation-triangle-fill me-2"></i>Error loading achievements</div>';
		}
	}

	function getAchievementIcon(achievementId) {
		const icons = {
			'destroy_100_townhalls': 'bi-trophy-fill',
			'win_50_battles': 'bi-award-fill',
			'reach_streak_30': 'bi-fire',
			'earn_1000_xp': 'bi-lightning-charge-fill',
			'complete_25_quizzes': 'bi-journal-check',
			'perfect_quiz_10': 'bi-star-fill'
		};
		return icons[achievementId] || 'bi-gem';
	}

	async function claimAchievement(achievementId, gemReward) {
		const confirmResult = await Swal.fire({
			title: '<span class="fw-bold">Unlock Streak Reward!</span>',
			html: `
				<div class="my-2">
					<div class="d-inline-flex align-items-center gap-2 px-4 py-2 rounded-pill shadow-sm" style="background: linear-gradient(135deg, ##fff3cd, ##ffe69c); border: 1px solid ##ffc107;">
						<i class="bi bi-lightning-charge-fill text-warning fs-4"></i>
						<span class="fw-bold fs-5 text-dark">+${gemReward * 2} XP</span>
						<span class="text-muted small">(${gemReward} Streak Pts)</span>
					</div>
				</div>
				<p class="text-muted small mt-2 mb-0">Claim now to add these points to your Leaderboard score!</p>
			`,
			iconHtml: '<i class="bi bi-trophy-fill text-warning" style="font-size: 2.6rem;"></i>',
			customClass: {
				popup: 'rounded-4 shadow-lg border-0',
				icon: 'border-0 bg-warning bg-opacity-10 rounded-circle p-3'
			},
			showCancelButton: true,
			confirmButtonColor: '##198754',
			cancelButtonColor: '##6c757d',
			confirmButtonText: 'Claim Now! ✨',
			cancelButtonText: 'Later'
		});
		if (!confirmResult.isConfirmed) return;

		const btn = event.target.closest('button');
		const originalText = btn.innerHTML;
		btn.innerHTML = '<span class="spinner-border spinner-border-sm me-1"></span>Claiming...';
		btn.disabled = true;

		try {
			const response = await fetch('<cfoutput>#event.buildLink("main.claimAchievement")#</cfoutput>', {
				method: 'POST',
				headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
				body: 'achievementId=' + encodeURIComponent(achievementId)
			});
			const data = await response.json();

			if (data.success) {
				await Swal.fire({
					title: '🎉 Streak Reward Claimed!',
					html: `<div class="fs-5 mb-2">You earned <strong class="text-success">+${gemReward * 2} XP</strong> (${gemReward} Streak Pts)!</div><div class="text-muted small">Keep logging in daily to unlock the next milestone!</div>`,
					icon: 'success',
					confirmButtonColor: '##198754',
					confirmButtonText: 'Awesome! 🚀',
					backdrop: `rgba(25, 135, 84, 0.25)`
				});
				// Reload achievements
				loadAchievements();
				// Reload stats
				loadUserStats();
			} else {
				if (window.showModernToast) {
					window.showModernToast('error', data.error || 'Failed to claim achievement');
				}
				btn.innerHTML = originalText;
				btn.disabled = false;
			}
		} catch (e) {
			console.error('Claim error:', e);
			if (window.showModernToast) {
				window.showModernToast('error', 'Network error. Please try again.');
			}
			btn.innerHTML = originalText;
			btn.disabled = false;
		}
	}

	// Profile Form Submit
	document.addEventListener('DOMContentLoaded', function() {
		const profileForm = document.getElementById('profileForm');
		if (profileForm) {
			profileForm.addEventListener('submit', async function(e) {
				e.preventDefault();

				const submitBtn = this.querySelector('button[type="submit"]');
				const originalText = submitBtn.innerHTML;
				submitBtn.innerHTML = '<span class="spinner-border spinner-border-sm me-1"></span>Saving...';
				submitBtn.disabled = true;

				const formData = new FormData(this);

				try {
					const response = await fetch('<cfoutput>#event.buildLink("main.updateProfile")#</cfoutput>', {
						method: 'POST',
						body: formData
					});
					const data = await response.json();

					if (data.success) {
						if (window.showModernToast) {
							window.showModernToast('success', data.message);
						}
						// Update session display name and navbar dropdown if nickname/photo changed
						if (data.nickname) {
							const displayEl = document.getElementById('displayName');
							if (displayEl) displayEl.textContent = data.nickname;
							const navName = document.querySelector('##profileDropdown span.fw-semibold');
							if (navName) navName.textContent = data.nickname;
						}
						if (data.profilePhoto) {
							const photoSrc = data.profilePhoto.startsWith('data:') ? data.profilePhoto : 'data:image/jpeg;base64,' + data.profilePhoto;
							const navBtn = document.getElementById('profileDropdown');
							if (navBtn) {
								let navImg = navBtn.querySelector('img');
								if (!navImg) {
									const icon = navBtn.querySelector('i.bi-person-circle');
									navImg = document.createElement('img');
									navImg.alt = 'Profile';
									navImg.className = 'rounded-circle';
									navImg.style.cssText = 'width: 24px; height: 24px; object-fit: cover;';
									if (icon) icon.replaceWith(navImg);
									else navBtn.prepend(navImg);
								}
								navImg.src = photoSrc;
							}
							const previewContainer = document.getElementById('profilePhotoPreview');
							if (previewContainer) {
								let modalImg = document.getElementById('currentProfileImg');
								if (!modalImg) {
									const icon = previewContainer.querySelector('i.bi-person-fill');
									modalImg = document.createElement('img');
									modalImg.id = 'currentProfileImg';
									modalImg.alt = 'Profile';
									modalImg.style.cssText = 'width: 100%; height: 100%; object-fit: cover;';
									if (icon) icon.replaceWith(modalImg);
									else previewContainer.prepend(modalImg);
								}
								modalImg.src = photoSrc;
							}
						}
						// Close modal after short delay
						setTimeout(() => {
							const modal = bootstrap.Modal.getInstance(document.getElementById('profileModal'));
							if (modal) modal.hide();
						}, 1000);
					} else {
						if (window.showModernToast) {
							window.showModernToast('error', data.error || 'Failed to update profile');
						}
					}
				} catch (e) {
					console.error('Profile update error:', e);
					if (window.showModernToast) {
						window.showModernToast('error', 'Network error. Please try again.');
					}
				} finally {
					submitBtn.innerHTML = originalText;
					submitBtn.disabled = false;
				}
			});
		}

		if (window.location.hash === '##profileModal' || window.location.hash === '##achievementsModal') {
			const targetModal = document.querySelector(window.location.hash);
			if (targetModal && window.bootstrap) {
				bootstrap.Modal.getOrCreateInstance(targetModal).show();
			}
		}
	});
	</script>
	<style>
		header, header .navbar, header .navbar-collapse {
			overflow: visible !important;
			z-index: 1030 !important;
		}
		.profile-dropdown-menu {
			min-width: 230px;
			border-radius: 14px;
			z-index: 1040 !important;
			animation: dropdownFadeSlide 0.2s ease-out;
		}
		.profile-dropdown-menu .dropdown-item {
			transition: background-color 0.18s ease, transform 0.18s ease;
		}
		.profile-dropdown-menu .dropdown-item:hover {
			background-color: rgba(102, 126, 234, 0.1);
			transform: translateX(4px);
		}
		@keyframes dropdownFadeSlide {
			from { opacity: 0; transform: translateY(-8px); }
			to { opacity: 1; transform: translateY(0); }
		}
		##achievementsList {
			perspective: 1000px;
		}
		.achievement-card {
			transition: transform 0.25s ease, box-shadow 0.25s ease;
			backface-visibility: hidden;
		}
		.achievement-card:hover {
			transform: translateY(-5px) !important;
			box-shadow: 0 14px 28px rgba(0, 0, 0, 0.12) !important;
		}
		.streak-3d-icon {
			display: inline-block;
			animation: streakFloat3D 2.4s ease-in-out infinite;
		}
		@keyframes streakFloat3D {
			0%, 100% { transform: translateY(0) rotateY(0deg) scale(1); }
			50% { transform: translateY(-3px) rotateY(18deg) scale(1.08); }
		}
	</style>
	</cfif>
</body>
</html>
</cfoutput>