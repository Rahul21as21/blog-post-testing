component singleton {
    property name="settings" inject="coldbox:setting:appSettings";
    variables.schemaReady = false;

    private void function ensureSchema(){
        if( variables.schemaReady ){
            return;
        }
        var options = { datasource: settings.dsn };
        queryExecute( "
            CREATE TABLE IF NOT EXISTS faq_questions (
                id VARCHAR(36) NOT NULL PRIMARY KEY,
                userId VARCHAR(64) NULL,
                username VARCHAR(100) NULL,
                question TEXT NOT NULL,
                answer TEXT NOT NULL,
                createdAt DATETIME DEFAULT CURRENT_TIMESTAMP
            )
        ", {}, options );
        variables.schemaReady = true;
    }

    public string function saveQuestion( string userId = "", string username = "", required string question, required string answer ){
        ensureSchema();
        var id = createUUID();
        var options = { datasource: settings.dsn };
        var sql = "
            INSERT INTO faq_questions ( id, userId, username, question, answer, createdAt )
            VALUES ( :id, :userId, :username, :question, :answer, NOW() )
        ";
        var params = {
            id: { value: id, cfsqltype: "cf_sql_varchar", maxlength: "36" },
            userId: { value: trim( arguments.userId ), cfsqltype: "cf_sql_varchar", maxlength: "64", null: !len( trim( arguments.userId ) ) },
            username: { value: trim( arguments.username ), cfsqltype: "cf_sql_varchar", maxlength: "100", null: !len( trim( arguments.username ) ) },
            question: { value: trim( arguments.question ), cfsqltype: "cf_sql_longvarchar" },
            answer: { value: trim( arguments.answer ), cfsqltype: "cf_sql_longvarchar" }
        };
        queryExecute( sql, params, options );
        return id;
    }

    public query function listQuestions(){
        ensureSchema();
        var options = { datasource: settings.dsn };
        return queryExecute( "
            SELECT id, userId, username, question, answer, createdAt
            FROM faq_questions
            ORDER BY createdAt DESC
        ", {}, options );
    }
}
