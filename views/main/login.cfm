<cfoutput>
    <div class="mt-5">
        <cfif structKeyExists(rc, "usererror")>
            <cfset error = rc.usererror />
            <script>
                document.addEventListener("DOMContentLoaded", function(){
                    window.showModernAlert("error", "Login Failed", "#encodeForJavaScript(error)#");
                });
            </script>
        </cfif>
    </div>
    <div class="container login-container mt-5">
        <div class="login-form">
            <div class="text-center">
                <img src="../assets/images/Login.png" width="250" height="150" alt="Login">
                <h1 class="h4 mt-2 mb-3">Login</h1>
            </div>
            <form method="post" id="login_form" action="/main/login">
                <div>
                    <label class="form-label">Username</label>
                    <input type="text" name="username" class="form-control">
                </div>
                <div class="mt-2">
                    <label class="form-label">Password</label>
                    <input type="password" name="password" class="form-control">
                </div>
                <div class="d-flex mt-2">
                     <p class="me-2">not registered yet ?</p>
                     <a href="#event.buildLink('main.sign_up')#">Sign-up</a>
                </div>
                <div class="text-center mt-2">
                    <button type="submit" class="btn btn-success" name="login">Login</button>
                </div>
            </form>
        </div>
    </div>
</cfoutput>