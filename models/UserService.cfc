component singleton {
	property name="userDAO" inject="DAO.user";

    public string function userRegistration( string username, string password){
        return userDAO.userRegister( argumentcollection = arguments );
    }

    public query function getUser(string username, string password){
        return userDAO.getUser( argumentcollection = arguments );
    }

    public string function savecomments(string postid, string name, string email, string website, string comments){
        return userDAO.savecomments( argumentcollection = arguments );
    }

    public query function listcomments( string id){
        return userDAO.listcomments( id = arguments.id );
    }

    public void function updatecomment( string name, string email, string website, string comments, string id ){
        userDAO.updatecomment( argumentcollection = arguments );
    }

    public query function getCommentById( string id, string postid = "" ){
        return userDAO.getCommentById( argumentcollection = arguments );
    }

    public function deletecomment( string id ){
        return userDAO.deletecomment( id = arguments.id );
    }

    public function countofcomments(){
        return userDAO.countofcomments();
    }

    public struct function likeComment( string commentId, string userId ){
        return userDAO.likeComment( argumentcollection = arguments );
    }
}