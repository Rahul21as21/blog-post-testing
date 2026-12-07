$(document).ready(function(){

    $("#category_form").validate({
        rules: {
            category_title: "required"
        },
        messages: {
            category_title: "Field should not be empty."
        }
    });

    $("#post_form").validate({
        rules: {
            post_title: "required",
            short_summary: "required",
            categories: "required",
            post_description: "required",
            author_name: "required"
        },
        messages: {
            post_title: "Field should not be empty.",
            short_summary: "Please enter a short summary.",
            categories: "Please select a category.",
            post_description: "Please enter post content.",
            author_name: "Please enter author name."
        },
        errorPlacement: function (error, element) {
            if (element.hasClass("select2-hidden-accessible")) {
                error.insertAfter(element.next(".select2-container"));
            } else if (element.closest(".input-group").length) {
                error.insertAfter(element.closest(".input-group"));
            } else {
                error.insertAfter(element);
            }
        }
    })

    $("#signup_form").validate({
        rules: {
            username:{
                required: true
            },
            password:{
                required: true
            },
            confirmpassword:{
                required: true,
                equalTo: '#password'
            } 
        },
        messages: {
            username:{
                required:  "Field should not be empty."
            },
            password:{
                required: "Please enter the password."
            },
            confirmpassword:{
             required: "Please enter the confirm password.",
             equalTo: 'both password must be same.'
            }
        }

    })

    $("#login_form").validate({
        rules: {
            username:{
                required : true
            },
            password: {
                required: true
            }
        },
        messages: {
            username: {
                required: "Please enter the username."
            },
            password: {
                required: "Please enter the password."
            }
        }
    })

    $("#comment_form").validate({
        rules: {
            name: {
                required: true
            },
            email: {
                required: true,
                email: true
            },
            comments: {
                required: true
            }
        },
        messages: {
            name: {
                required: "Field should not be empty."
            },
            email: {
                required: "Please enter an email address.",
                email: "Please enter a valid email address."
            },
            comments: {
                required: "Please enter a comment."
            }
        }
    })

    $('.js-example-basic-multiple').select2();
    $("#category_listing").select2( { width: '100%' } );

    $(document).on("click", "a[data-swal-confirm]", function(e){
        e.preventDefault();
        var href = $(this).attr("href");
        var msg = $(this).data("swal-confirm") || "Are you sure you want to delete this item?";
        if (typeof Swal !== "undefined") {
            Swal.fire({
                title: "Confirm Delete",
                text: msg,
                icon: "warning",
                showCancelButton: true,
                confirmButtonColor: "#dc3545",
                cancelButtonColor: "#6c757d",
                confirmButtonText: "Yes, delete it",
                cancelButtonText: "Cancel",
                reverseButtons: true
            }).then(function(result){
                if (result.isConfirmed) {
                    window.location.href = href;
                }
            });
        } else if (confirm(msg)) {
            window.location.href = href;
        }
    });

    $(document).on("submit", "form[data-swal-confirm]", function(e){
        var form = this;
        if ($(form).data("swal-confirmed")) {
            return true;
        }
        e.preventDefault();
        var msg = $(form).data("swal-confirm") || "Are you sure you want to delete this item?";
        if (typeof Swal !== "undefined") {
            Swal.fire({
                title: "Confirm Delete",
                text: msg,
                icon: "warning",
                showCancelButton: true,
                confirmButtonColor: "#dc3545",
                cancelButtonColor: "#6c757d",
                confirmButtonText: "Yes, delete it",
                cancelButtonText: "Cancel",
                reverseButtons: true
            }).then(function(result){
                if (result.isConfirmed) {
                    $(form).data("swal-confirmed", true);
                    form.submit();
                }
            });
        } else if (confirm(msg)) {
            $(form).data("swal-confirmed", true);
            form.submit();
        }
    });
});

window.showModernToast = function(icon, title){
    if (typeof Swal === "undefined") return;
    Swal.fire({
        toast: true,
        position: "top-end",
        icon: icon || "info",
        title: title,
        showConfirmButton: false,
        timer: 3500,
        timerProgressBar: true
    });
};

window.showModernAlert = function(icon, title, text){
    if (typeof Swal === "undefined") return;
    Swal.fire({
        icon: icon || "info",
        title: title,
        text: text,
        confirmButtonColor: "#0d6efd"
    });
};