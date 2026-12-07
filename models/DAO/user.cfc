component singleton {
	property name="settings" inject="coldbox:setting:appSettings";

    public string function userRegister( string username, string password){
        var options = { datasource: settings.dsn };
        var sql = "
            INSERT INTO users (username, password) 
            VALUES(
                :username,
                :password
            )
        ";

        params.username = {value: arguments.username, cfsqltype: "cf_sql_varchar",  maxlength: "255"};
        params.password = {value: arguments.password, cfsqltype: "cf_sql_varchar",  maxlength: "255"};

        queryExecute( sql, params, options );
    }

    public query function getUser(string username, string password){
        var options = { datasource: settings.dsn };
        var res =  "";
        var sql = "
            SELECT * FROM users
            WHERE 
            username = :username 
            AND
            password = :password
            AND isActive = 1  
        ";

        params.username = {value: arguments.username, cfsqltype: "cf_sql_varchar",  maxlength: "255"};
        params.password = {value: arguments.password, cfsqltype: "cf_sql_varchar",  maxlength: "255"};

        res = queryExecute( sql, params, options );
        return res;
    }

    public void function savecomments( string postid, string name, string email, string website, string comments ){
        
        var id = createUUID();
        var options = { datasource: settings.dsn };
        var sql = "
            INSERT INTO comments ( id, postId, name, email, website, description)
            VALUES(
                :id,
                :postid,
                :name,
                :email,
                :website,
                :comments
            )
        ";

        params.id = {value: id, cfsqltype: "cf_sql_varchar", maxlength: "35"};
        params.postid = {value: arguments.postid, cfsqltype: "cf_sql_varchar", maxlength: "35"};
        params.name = {value: arguments.name, cfsqltype: "cf_sql_varchar", maxlength: "255"};
        params.email = {value: arguments.email, cfsqltype: "cf_sql_varchar", maxlength: "255"};
        params.website = {value: arguments.website, cfsqltype: "cf_sql_varchar", maxlength: "255"};
        params.comments = {value: arguments.comments};

        var res = queryExecute( sql, params, options );

    }

    public void function updatecomment( string name, string email, string website, string comments, string id ){
        var options = { datasource: settings.dsn };
        var sql = "
            UPDATE comments SET
            name = :name,
            email = :email,
            website = :website,
            description = :comments
            WHERE id = :id
        ";

            params.name = {value: arguments.name, cfsqltype: "cf_sql_varchar",  maxlength: "255"};
            params.email = {value: arguments.email, cfsqltype: "cf_sql_varchar",  maxlength: "255"};
            params.website = {value: arguments.website, cfsqltype: "cf_sql_varchar",  maxlength: "255"};
            params.comments = {value: arguments.comments};
            params.id = {value: arguments.id, cfsqltype: "cf_sql_varchar",  maxlength: "35"};

            queryExecute( sql, params, options );
    }

    public query function getCommentById( string id, string postid = "" ){
        var options = { datasource: settings.dsn };
        var params = {
            id: {value: arguments.id, cfsqltype: "cf_sql_varchar", maxlength: "35"}
        };
        var sql = "
            SELECT id, postId, name, email, website, description, createdAt
            FROM comments
            WHERE id = :id AND isActive = 1
        ";
        if(len(trim(arguments.postid)) != 0){
            sql &= " AND postId = :postid";
            params.postid = {value: trim(arguments.postid), cfsqltype: "cf_sql_varchar", maxlength: "35"};
        }
        return queryExecute( sql, params, options );
    }

    public query function listcomments( string id ){
        var res = "";
        var options = { datasource: settings.dsn };
        var params = {};
        var sql = "
             SELECT * FROM comments WHERE 1=1 AND isActive = 1
        ";

        if(len(arguments.id) != 0){
            sql &= "AND postid = :id";
            
            params.id = {value: arguments.id, cfsqltype: "cf_sql_varchar", maxlength: "35"};
        }

        res = queryExecute( sql, params, options );
        
        return res;
    }

    public query function countofcomments(){
        var res = "";
        var options = { datasource: settings.dsn };
        var params = {};
        var sql = "
             SELECT COUNT(*) AS commentcount FROM comments WHERE isActive = 1       
         ";

        res = queryExecute( sql, params, options );
        return res;
    }

    public function deletecomment( string id ){
        var options = { datasource: settings.dsn };
        var sql = "
              UPDATE comments SET 
              isActive = 0
              WHERE id = :id
        ";

        params.id = {value: arguments.id, cfsqltype: "cf_sql_varchar", maxlength: "35"};

        queryExecute( sql, params, options );
    }

    public struct function likeComment( string commentId, string userId ){
        var options = { datasource: settings.dsn };
        queryExecute( "
            CREATE TABLE IF NOT EXISTS comment_likes (
                id VARCHAR(36) NOT NULL PRIMARY KEY,
                commentId VARCHAR(36) NOT NULL,
                userId VARCHAR(64) NOT NULL,
                createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
                UNIQUE KEY uq_comment_user (commentId, userId)
            )
        ", {}, options );

        var existing = queryExecute(
            "SELECT id FROM comment_likes WHERE commentId = :commentId AND userId = :userId",
            {
                commentId: { value: trim( arguments.commentId ), cfsqltype: "cf_sql_varchar", maxlength: "36" },
                userId: { value: trim( arguments.userId ), cfsqltype: "cf_sql_varchar", maxlength: "64" }
            },
            options
        );

        if( existing.recordCount ){
            queryExecute(
                "DELETE FROM comment_likes WHERE commentId = :commentId AND userId = :userId",
                {
                    commentId: { value: trim( arguments.commentId ), cfsqltype: "cf_sql_varchar", maxlength: "36" },
                    userId: { value: trim( arguments.userId ), cfsqltype: "cf_sql_varchar", maxlength: "64" }
                },
                options
            );
            return { "liked": false, "unliked": true };
        }

        queryExecute(
            "INSERT INTO comment_likes ( id, commentId, userId ) VALUES ( :id, :commentId, :userId )",
            {
                id: { value: createUUID(), cfsqltype: "cf_sql_varchar", maxlength: "36" },
                commentId: { value: trim( arguments.commentId ), cfsqltype: "cf_sql_varchar", maxlength: "36" },
                userId: { value: trim( arguments.userId ), cfsqltype: "cf_sql_varchar", maxlength: "64" }
            },
            options
        );

        return { "liked": true, "unliked": false };
    }
}