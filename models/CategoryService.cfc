component singleton {
	property name="categoryDAO" inject="DAO.category";

    public string function categorysave( string title, string description, string id ){
        return categoryDAO.categorysave( argumentCollection = arguments );
    }

    public query function listcategory( string id ){
        return categoryDAO.listcategory(id = arguments.id);
    }

    public query function groupingcategory( string id ){
        return categoryDAO.groupingcategory( id = arguments.id );
    }

    public function deletecategory( string id ){
        return categoryDAO.deletecategory( id = arguments.id );
    }

}