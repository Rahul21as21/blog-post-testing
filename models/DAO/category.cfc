component singleton {
	property name="settings" inject="coldbox:setting:appSettings";


    public string function categorysave( string title, string description, string id ){
        if(arguments.id != 0){
            var options = { datasource: settings.dsn };
            var sql = "
                UPDATE categories
                SET 
                category_title = :title,
                category_description = :description
                WHERE id = :id
            ";

            params.title = {value: arguments.title, cfsqltype: "cf_sql_varchar", maxlength: "255"};
            params.description = {value: arguments.description ,cfsqltype: "CF_SQL_LONGNVARCHAR"};
            params.id = {value: arguments.id, cfsqltype: "cf_sql_varchar", maxlength: "35"};

            queryExecute( sql, params, options );
        }
        else{
            var id = createUUID();
            var options = { datasource: settings.dsn };
            var sql = "
                INSERT INTO categories (id, category_title, category_description)
                VALUES
                (
                    :id,
                    :title,
                    :description
                )
            ";

            params.id = { value: id, cfsqltype: "cf_sql_varchar", maxlength: "35" };
            params.title = { value: arguments.title, cfsqltype: "cf_sql_varchar", maxlength: "255" };
            params.description = { value: arguments.description };

            queryExecute( sql, params, options );
        }
    }

    public query function listcategory(string id){
        var res = "";
        var params = {};
        var options = { datasource: settings.dsn };
        var sql = "
                SELECT * FROM categories WHERE 1=1 AND isActive = 1
        ";

        if(len(arguments.id) != 0){
            sql &= "AND id = :id";

            params.id = {value: arguments.id, cfsqltype: "cf_sql_varchar", maxlength: "35"};
        }

        res = queryExecute( sql, params, options );

        return res;
    }

    public function groupingcategory( string id ){
        var options = { datasource: settings.dsn };
        var res = "";
        var params = {};
        var sql = "
                SELECT * FROM categories INNER JOIN posts_categories ON posts_categories.categoryId = categories.id
                WHERE 1=1 AND isActive = 1
        ";

        if(len(arguments.id) != 0){
            sql &= "AND categories.id = :id";

            params.id = {value: arguments.id, cfsqltype: "cf_sql_varchar", maxlength: "35"};
        }

        res = queryExecute( sql, params, options );

        return res;
    }

    public function deletecategory( string id ){
        var options = { datasource: settings.dsn };

        var sql = "
           UPDATE categories 
           SET 
           isActive = 0
           WHERE id = #arguments.id#
        "
        // params = { value: arguments.id, cf_sql_varchar: "cf_sql_varchar", maxlength: "35" };

        queryExecute( sql, {}, options );
    }

}