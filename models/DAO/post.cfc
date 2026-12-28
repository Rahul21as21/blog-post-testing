component singleton {
	property name="settings" inject="coldbox:setting:appSettings";
    variables.schemaReady = false;
    variables.draftSchemaReady = false;

    private void function ensureSchema(){
        if( !variables.draftSchemaReady ){
            var draftOptions = { datasource: settings.dsn };
            var statusColCheck = queryExecute( "SHOW COLUMNS FROM posts LIKE 'post_status'", {}, draftOptions );
            if( !statusColCheck.recordCount ){
                queryExecute( "ALTER TABLE posts ADD COLUMN post_status VARCHAR(20) NOT NULL DEFAULT 'published'", {}, draftOptions );
            }
            variables.draftSchemaReady = true;
        }
        if( variables.schemaReady ){
            return;
        }
        var options = { datasource: settings.dsn };
        var colCheck = queryExecute( "SHOW COLUMNS FROM posts LIKE 'image_path'", {}, options );
        if( !colCheck.recordCount ){
            queryExecute( "ALTER TABLE posts ADD COLUMN image_path VARCHAR(255) NULL", {}, options );
        }
        var webColCheck = queryExecute( "SHOW COLUMNS FROM posts LIKE 'website_link'", {}, options );
        if( !webColCheck.recordCount ){
            queryExecute( "ALTER TABLE posts ADD COLUMN website_link VARCHAR(255) NULL", {}, options );
        }
        var authorColCheck = queryExecute( "SHOW COLUMNS FROM posts LIKE 'author_name'", {}, options );
        if( !authorColCheck.recordCount ){
            queryExecute( "ALTER TABLE posts ADD COLUMN author_name VARCHAR(100) NULL", {}, options );
        }
        var summaryColCheck = queryExecute( "SHOW COLUMNS FROM posts LIKE 'short_summary'", {}, options );
        if( !summaryColCheck.recordCount ){
            queryExecute( "ALTER TABLE posts ADD COLUMN short_summary VARCHAR(255) NOT NULL DEFAULT ''", {}, options );
        }
        queryExecute( "
            CREATE TABLE IF NOT EXISTS comment_likes (
                id VARCHAR(36) NOT NULL PRIMARY KEY,
                commentId VARCHAR(36) NOT NULL,
                userId VARCHAR(64) NOT NULL,
                createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
                UNIQUE KEY uq_comment_user (commentId, userId)
            )
        ", {}, options );
        variables.schemaReady = true;
    }

    public string function postsave( string title, string categories, string description, string id, string imagePath = "", string websiteLink = "", string authorName = "", string shortSummary = "", string postStatus = "published" ){
        ensureSchema();
        var params = {};
        var normalizedStatus = ( lCase( trim( arguments.postStatus ) ) EQ "draft" ) ? "draft" : "published";
        if(len(arguments.id) != 0){
            var options = { datasource: settings.dsn };
            var sql = "
                    UPDATE posts 
                    SET 
                    post_title = :title,
                    post_description = :description,
                    website_link = :websiteLink,
                    author_name = :authorName,
                    short_summary = :shortSummary,
                    post_status = :postStatus
            ";
            if( len( trim( arguments.imagePath ) ) ){
                sql &= ", image_path = :imagePath ";
                params.imagePath = { value: trim( arguments.imagePath ), cfsqltype: "cf_sql_varchar", maxlength: "255" };
            }
            sql &= " WHERE id = :id";

            params.title = {value: arguments.title, cfsqltype: "cf_sql_varchar",  maxlength: "255"};
            params.description = {value: arguments.description};
            params.websiteLink = { value: trim( arguments.websiteLink ), cfsqltype: "cf_sql_varchar", maxlength: "255", null: !len( trim( arguments.websiteLink ) ) };
            params.authorName = { value: trim( arguments.authorName ), cfsqltype: "cf_sql_varchar", maxlength: "100", null: !len( trim( arguments.authorName ) ) };
            params.shortSummary = { value: trim( arguments.shortSummary ), cfsqltype: "cf_sql_varchar", maxlength: "255" };
            params.postStatus = { value: normalizedStatus, cfsqltype: "cf_sql_varchar", maxlength: "20" };
            var params = {};
        params.id = {value: arguments.id, cfsqltype: "cf_sql_varchar", maxlength: "35"};

            queryExecute( sql, params, options );

            var categorymapping = mappingupdate( arguments.id, arguments.categories);
            return arguments.id;
        }
        else{
            var newId = createUUID();
            var options = { datasource: settings.dsn };
            var sql = "
                INSERT INTO posts ( id, post_title, post_description, image_path, website_link, author_name, short_summary, post_status, createdAt ) VALUES
                (
                    :id,
                    :title,
                    :description,
                    :imagePath,
                    :websiteLink,
                    :authorName,
                    :shortSummary,
                    :postStatus,
                    NOW()
                )
            ";

            params.id = { value: newId, cfsqltype: "cf_sql_varchar", maxlength: "35"};
            params.title = { value: arguments.title, cfsqltype: "cf_sql_varchar", maxlength: "255"};
            params.description = { value: arguments.description};
            params.imagePath = { value: trim( arguments.imagePath ), cfsqltype: "cf_sql_varchar", maxlength: "255", null: !len( trim( arguments.imagePath ) ) };
            params.websiteLink = { value: trim( arguments.websiteLink ), cfsqltype: "cf_sql_varchar", maxlength: "255", null: !len( trim( arguments.websiteLink ) ) };
            params.authorName = { value: trim( arguments.authorName ), cfsqltype: "cf_sql_varchar", maxlength: "100", null: !len( trim( arguments.authorName ) ) };
            params.shortSummary = { value: trim( arguments.shortSummary ), cfsqltype: "cf_sql_varchar", maxlength: "255" };
            params.postStatus = { value: normalizedStatus, cfsqltype: "cf_sql_varchar", maxlength: "20" };

            queryExecute( sql, params, options );

            var categorymapping = categorymapping( newId, arguments.categories);
            return newId;
        }
    }

    public string function categorymapping( string postid, string categories){
        var categoryid = listToArray(arguments.categories);

        for (var i=1; i <= arrayLen(categoryid);i++){
            var options = { datasource: settings.dsn };
            var sql = "
                INSERT INTO posts_categories (postId, categoryId) VALUES
                (
                    :postId,
                    :categoryId
                )
            ";

            var params = {};
            params.postId = {value: arguments.postid, cfsqltype: "cf_sql_varchar", maxlength: "35"};
            params.categoryId = {value: categoryid[i], cfsqltype: "cf_sql_varchar", maxlength: "35"};

            queryExecute( sql, params, options );
        }
    }

    public function mappingupdate( string postid, string categories){
        var options = { datasource: settings.dsn };

        var sql = "
               DELETE FROM posts_categories WHERE postid = :postid
        ";

        var params = {};
        params.postid = {value: arguments.postid, cfsqltype: "cf_sql_varchar", maxlength: "35"};

        queryExecute( sql, params, options );

        var categoryid = listToArray(arguments.categories);

        for (var i=1; i <= arrayLen(categoryid);i++){
            var options = { datasource: settings.dsn };
            var sql = "
                INSERT INTO posts_categories (postId, categoryId) VALUES
                (
                    :postId,
                    :categoryId
                )
            ";

            params.postId = {value: arguments.postid, cfsqltype: "cf_sql_varchar", maxlength: "35"};
            params.categoryId = {value: categoryid[i], cfsqltype: "cf_sql_varchar", maxlength: "35"};

            queryExecute( sql, params, options );
        }

    }

    public query function listing_blogpost( string id = "", string search = "", string postStatus = "published" ){
        ensureSchema();
        var res = "";
        var params = {};
        var options = { datasource: settings.dsn };
        var sql = "
            SELECT *, 
            (
                SELECT COUNT(id) FROM comments WHERE comments.postid = p.id AND isActive = 1
            ) AS count
            FROM posts AS p 
            WHERE 1=1
            AND p.isActive = 1
        ";

        if(len(arguments.id) != 0){
            sql &= " AND p.id = :id";

            var params = {};
        params.id = {value: arguments.id, cfsqltype: "cf_sql_varchar", maxlength: "35"};
        } else if( len( trim( arguments.postStatus ) ) ){
            sql &= " AND p.post_status = :postStatus";
            params.postStatus = { value: lCase( trim( arguments.postStatus ) ), cfsqltype: "cf_sql_varchar", maxlength: "20" };
        }

        if(len(trim(arguments.search)) != 0){
            sql &= " AND (p.post_title LIKE :search OR p.post_description LIKE :search)";

            params.search = {value: "%" & trim(arguments.search) & "%", cfsqltype: "cf_sql_varchar"};
        }

        sql &= " ORDER BY p.createdAt DESC";

        res = queryExecute( sql, params, options);

        return res;
    }

    public query function postlist( string postid = "", string titleid = "", string month = "", string year = "", string search = "", string sortBy = "recent", numeric limit = 0 ){
        ensureSchema();
        var res = "";
        var params = {};
        var options = { datasource: settings.dsn };
        var sql = " 
            SELECT p.*, LEFT(p.post_description, 200) AS short_description, GROUP_CONCAT(c.category_title) AS category,
            (SELECT COUNT(cm.id) FROM comments cm WHERE cm.postId = p.id AND cm.isActive = 1) AS comment_count
            FROM posts AS p 
            LEFT JOIN posts_categories AS pc ON pc.postId = p.id 
            LEFT JOIN categories AS c ON c.id = pc.categoryId
            WHERE 1=1 AND p.isActive = 1 AND p.post_status = 'published'
        ";

        if(len(arguments.postid) != 0) {
            sql &= " AND p.id = :postid";

            params.postid = {value: arguments.postid, cfsqltype: "cf_sql_varchar", maxlength: "35"};
        }

        if(len(arguments.titleid) != 0){
            sql &= " AND pc.categoryId = :titleid";

            params.titleid = {value: arguments.titleid, cfsqltype: "cf_sql_varchar", maxlength: "35"};
        }

        if(len(arguments.month) != 0 && len(arguments.year) != 0){
            sql &= " AND MONTH(p.createdAt) = :month AND YEAR(p.createdAt) = :year";

            params.month = {value: arguments.month, cfsqltype: "cf_sql_integer"};
            params.year = {value: arguments.year, cfsqltype: "cf_sql_integer"};
        }

        if(len(trim(arguments.search)) != 0){
            sql &= " AND (p.post_title LIKE :search OR p.post_description LIKE :search OR c.category_title LIKE :search)";

            params.search = {value: "%" & trim(arguments.search) & "%", cfsqltype: "cf_sql_varchar"};
        }

        if(len(arguments.postid) == 0){
            if( arguments.sortBy == "popular" ){
                sql &= " GROUP BY p.id ORDER BY comment_count DESC, p.createdAt DESC";
            } else {
                sql &= " GROUP BY p.id ORDER BY p.createdAt DESC";
            }
        }

        if( arguments.limit > 0 ){
            sql &= " LIMIT :rowLimit";
            params.rowLimit = { value: int( arguments.limit ), cfsqltype: "cf_sql_integer" };
        }

        res = queryExecute( sql, params, options );

        return res;
    }

    public query function getmapping_data(){
        var res= "";
        var params = {};
        var options = { datasource: settings.dsn };
        var sql = "
              SELECT * FROM posts_categories WHERE 1=1 AND postId = :id
        ";

        params.id = {value: arguments.id, cfsqltype: "cf_sql_varchar", maxlength: "35"}

        res = queryExecute( sql, params, options );

        return res;
    }

    public query function getdate(){
        ensureSchema();
        var res = "";
        var params = {};
        var options = { datasource: settings.dsn };
        var sql = "
               SELECT DISTINCT MONTH(createdAt) AS MONTH, YEAR(createdAt) AS YEAR
               FROM posts
               WHERE 1=1 AND isActive = 1 AND post_status = 'published' AND createdAt IS NOT NULL
               ORDER BY YEAR(createdAt) DESC, MONTH(createdAt) DESC
               LIMIT 12
        ";

        res = queryExecute( sql, params, options );

        return res;
    }

    public function deletelist( string id ){
        var options = { datasource: settings.dsn };

        var sql = "
        UPDATE posts 
        SET 
        isActive = 0
        WHERE
        id = :id";

        var params = {};
        params.id = {value: arguments.id, cfsqltype: "cf_sql_varchar", maxlength: "35"};

        queryExecute( sql, params, options );
    }

    public void function publishDraft( string id ){
        ensureSchema();
        var options = { datasource: settings.dsn };
        queryExecute(
            "UPDATE posts SET post_status = 'published' WHERE id = :id AND isActive = 1",
            { id: { value: arguments.id, cfsqltype: "cf_sql_varchar", maxlength: "35" } },
            options
        );
    }

    public void function rejectDraft( string id ){
        ensureSchema();
        var options = { datasource: settings.dsn };
        var idParam = { id: { value: arguments.id, cfsqltype: "cf_sql_varchar", maxlength: "35" } };
        queryExecute( "DELETE FROM posts_categories WHERE postId = :id", idParam, options );
        queryExecute( "DELETE FROM posts WHERE id = :id AND post_status = 'draft'", idParam, options );
    }

    public query function getallblog(){
        ensureSchema();
        var res = "";
        var options = { datasource: settings.dsn };
        var params = {};
        var sql = "
            SELECT
                (SELECT COUNT(id) FROM posts WHERE isActive = 1 AND post_status = 'published') AS postcount,
                (SELECT COUNT(comments.id) FROM comments INNER JOIN posts ON posts.id = comments.postid WHERE comments.isActive = 1 AND posts.isActive = 1 AND posts.post_status = 'published') AS commentcount,
                (SELECT createdAt FROM posts WHERE isActive = 1 AND post_status = 'published' AND createdAt IS NOT NULL ORDER BY createdAt ASC LIMIT 1) AS first_date
        ";

        res = queryExecute( sql, params, options );
        return res;
    }

    public query function blogpostlist( string postid ){
        var res = "";
        var options = { datasource: settings.dsn };
        var params = {};
        var sql = "
             SELECT p.*, c.category_title FROM posts AS p
             LEFT JOIN comments AS cm ON cm.postId = p.id
             INNER JOIN posts_categories AS pc ON pc.postId = p.id 
             LEFT JOIN categories AS c ON c.id = pc.categoryId
             WHERE 1=1 AND p.isActive=1 AND p.post_status = 'published' 
        ";

        if(len(arguments.postid) != 0){
            sql &= "AND p.id = :postid ORDER BY c.createdAt DESC";

            params.postid = {value: arguments.postid, cfsqltype: "cf_sql_varchar", maxlength: "35"};
        }

        res =  queryExecute( sql, params, options );
        return res;
    }

    public query function getcomments( string postid = "", string currentUserId = "", numeric limit = 0 ){
        ensureSchema();
        var res = "";
        var options = { datasource: settings.dsn };
        var params = {};
        var sql = "
            SELECT comments.id, comments.postId, posts.post_title, comments.name, comments.email, comments.website, comments.description, comments.createdAt,
            u.profile_photo AS author_photo,
            COALESCE(NULLIF(TRIM(u.nickname), ''), comments.name) AS display_name,
            (SELECT COUNT(*) FROM comment_likes cl WHERE cl.commentId = comments.id) AS like_count,
            CASE WHEN EXISTS (
                SELECT 1 FROM comment_likes cl2 WHERE cl2.commentId = comments.id AND cl2.userId = :currentUserId
            ) THEN 1 ELSE 0 END AS user_liked
            FROM posts 
            INNER JOIN comments 
            ON comments.postId = posts.id
            LEFT JOIN users u
            ON (u.username = comments.name OR u.nickname = comments.name)
            WHERE posts.isActive = 1 AND posts.post_status = 'published' AND comments.isActive = 1
        ";
        params.currentUserId = { value: trim( arguments.currentUserId ), cfsqltype: "cf_sql_varchar", maxlength: "64" };

        if(len(arguments.postid) != 0){
            sql &= " AND posts.id = :postid";

            params.postid = {value: arguments.postid, cfsqltype: "cf_sql_varchar", maxlength: "35"};
        }

        sql &= " ORDER BY comments.createdAt DESC";

        if( arguments.limit > 0 ){
            sql &= " LIMIT :rowLimit";
            params.rowLimit = { value: int( arguments.limit ), cfsqltype: "cf_sql_integer" };
        }

        res =  queryExecute( sql, params, options );
        return res;
    }
}