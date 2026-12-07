<cfoutput>
    <div class="container login-container mt-2">
        <div class="login-form">
            <div class="text-center">
               <h1 class="h3">Sign-up</h1>
            </div>
            <form method="post" id="signup_form">
                <div>
                    <label class="form-label">Username</label>
                    <input type="text" name="username" id="username" class="form-control">
                </div>
                <div class="mt-2">
                    <label class="form-label">Password</label>
                    <input type="password" name="password" id="password" class="form-control">
                </div>
                <div class="mt-2">
                    <label class="form-label">Confirm Password</label>
                    <input type="password" name="confirmpassword" id="confirmpassword" class="form-control">
                </div>
                <div class="text-center mt-4">
                    <button class="btn btn-success" name="sign-in">Submit</button>
                </div>
                <div class="d-flex ms-4 mt-2">
                     <p class="me-2">Already have an account ?</p>
                     <a href="#event.buildLink('main.login')#">Login</a>
                </div>
            </form>
        </div>
    </div>
    <cfif structKeyExists(form, "sign-in")>
        <cflocation url="#event.buildLink("main.login")#">
    </cfif>
</cfoutput>