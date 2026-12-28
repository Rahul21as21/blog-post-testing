component singleton {
	property name="postDAO" inject="DAO.post";

    public string function postsave( string title, string categories, string description, string id, string imagePath = "", string websiteLink = "", string authorName = "", string shortSummary = "", string postStatus = "published" ){
        return postDAO.postsave( argumentCollection = arguments );
    }

    public query function postlist( string postid = "", string titleid = "", string month = "", string year = "", string search = "", string sortBy = "recent", numeric limit = 0 ){
        return postDAO.postlist( argumentCollection = arguments );
    }

    public query function listing_blogpost( string id = "", string search = "", string postStatus = "published" ){
        return postDAO.listing_blogpost( argumentCollection = arguments );
    }

    public void function publishDraft( string id ){
        postDAO.publishDraft( id = arguments.id );
    }

    public void function rejectDraft( string id ){
        postDAO.rejectDraft( id = arguments.id );
    }

    public query function getmapping_data( string id ){
        return postDAO.getmapping_data( id = arguments.id )
    }

    public query function getdate(){
        return postDAO.getdate();
    }

    public function deletelist( string id ){
        return postDAO.deletelist( id = arguments.id );
    }

    public query function getallblog(){
        return postDAO.getallblog();
    }

    public query function blogpostlist( string postid ){
        return postDAO.blogpostlist( postid = arguments.postid );
    }

    public query function getcomments( string postid = "", string currentUserId = "", numeric limit = 0 ){
        return postDAO.getcomments( argumentcollection = arguments );
    }

    public query function testSqlInjectionService(){
        return queryExecute( "SELECT * FROM posts WHERE title = '#form.title#'" );
    }
}