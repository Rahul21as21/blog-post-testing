component singleton {

    private struct function getConfig(){
        var cfg = {
            "geminiApiKey": "",
            "model": "gemini-3.1-flash-lite-preview"
        };
        var configPath = expandPath( "/config/ai_config.json" );
        if( !fileExists( configPath ) ){
            configPath = getDirectoryFromPath( getCurrentTemplatePath() ) & "../config/ai_config.json";
        }
        if( fileExists( configPath ) ){
            try {
                var parsed = deserializeJSON( fileRead( configPath, "UTF-8" ) );
                if( isStruct( parsed ) ){
                    if( structKeyExists( parsed, "geminiApiKey" ) ){
                        cfg.geminiApiKey = trim( parsed.geminiApiKey );
                    }
                    if( structKeyExists( parsed, "model" ) && len( trim( parsed.model ) ) ){
                        cfg.model = trim( parsed.model );
                    }
                }
            } catch( any e ){}
        }
        if( !len( cfg.geminiApiKey ) && structKeyExists( server, "system" ) && structKeyExists( server.system, "environment" ) && structKeyExists( server.system.environment, "GEMINI_API_KEY" ) ){
            cfg.geminiApiKey = trim( server.system.environment.GEMINI_API_KEY );
        }
        return cfg;
    }

    public boolean function isConfigured(){
        return len( getConfig().geminiApiKey ) > 0;
    }

    public struct function generateBlogDraft( required string topic, string tone = "Professional", string length = "Medium" ){
        var cfg = getConfig();
        if( !len( cfg.geminiApiKey ) ){
            return {
                "success": false,
                "error": "AI writer is not set up yet. Please add your Gemini API key in config/ai_config.json."
            };
        }

        var wordTarget = arguments.length EQ "Short" ? "200-300" : ( arguments.length EQ "Detailed" ? "600-800" : "350-500" );
        var promptText = "Write a blog post about '" & arguments.topic & "' in a " & arguments.tone & " tone, around " & wordTarget & " words. "
            & "Return ONLY valid JSON with two string keys: ""title"" and ""description"". Do not wrap in markdown code fences.";

        var payload = {
            "contents": [
                {
                    "parts": [
                        { "text": promptText }
                    ]
                }
            ]
        };

        var endpoint = "https://generativelanguage.googleapis.com/v1beta/models/" & cfg.model & ":generateContent";
        var httpRes = "";
        try {
            cfhttp( url=endpoint, method="post", timeout="30", charset="utf-8", encodeurl="false", result="httpRes" ){
                cfhttpparam( type="header", name="Content-Type", value="application/json" );
                cfhttpparam( type="header", name="x-goog-api-key", value=cfg.geminiApiKey );
                cfhttpparam( type="body", value=serializeJSON( payload ) );
            }
        } catch( any e ){
            return { "success": false, "error": "Unable to reach the AI service right now. Please check your internet connection and try again." };
        }

        var statusCode = val( listFirst( httpRes.statusCode ?: "0", " " ) );
        if( statusCode < 200 || statusCode >= 300 ){
            var friendlyErr = "Unable to generate a draft right now. Please try again in a moment.";
            if( statusCode EQ 401 || statusCode EQ 403 ){
                friendlyErr = "Your AI API key appears invalid or lacks permission. Please check your key in config/ai_config.json.";
            } else if( statusCode EQ 429 ){
                friendlyErr = "AI usage limit reached for now. Please wait a moment and try again.";
            } else if( statusCode EQ 404 ){
                friendlyErr = "The configured AI model is currently unavailable. Please update the model setting and try again.";
            }
            return { "success": false, "error": friendlyErr };
        }

        try {
            var body = deserializeJSON( httpRes.fileContent );
            var rawText = structKeyExists( body, "candidates" ) && arrayLen( body.candidates )
                ? body.candidates[1].content.parts[1].text
                : "";
            rawText = reReplace( trim( rawText ), "^```(?:json)?\s*|\s*```$", "", "all" );
            var startBrace = find( "{", rawText );
            var endBrace = len( rawText ) - find( "}", reverse( rawText ) ) + 1;
            if( startBrace > 0 && endBrace > startBrace ){
                rawText = mid( rawText, startBrace, endBrace - startBrace + 1 );
            }
            var draft = deserializeJSON( rawText );
            return {
                "success": true,
                "title": trim( draft.title ?: arguments.topic ),
                "description": trim( draft.description ?: "" )
            };
        } catch( any e ){
            return { "success": false, "error": "The AI returned an unexpected response format. Please click Generate Draft to try again." };
        }
    }

    public struct function answerFromDatabase( required string question, required string dbContext ){
        var cfg = getConfig();
        if( !len( cfg.geminiApiKey ) ){
            return {
                "success": false,
                "error": "AI Help is not set up yet. Please try again later."
            };
        }

        var promptText = "You are a helpful assistant for this blog website. "
            & "STRICT RULES: "
            & "1) Answer the user's question by synthesizing and explaining ONLY the facts found in the REFERENCE CONTENT below. "
            & "2) Write a clear, natural, well-structured response tailored to the user's question — do NOT dump raw rows and do NOT say 'According to our database', 'Based on the database', or mention any database. "
            & "3) Do NOT use any outside knowledge or facts not present in the REFERENCE CONTENT. "
            & "4) If the REFERENCE CONTENT does not contain the answer, reply ONLY with: ""Sorry, I don't have information about that right now."" "
            & chr(10) & chr(10)
            & "REFERENCE CONTENT:" & chr(10) & arguments.dbContext & chr(10) & chr(10)
            & "USER QUESTION: " & arguments.question;

        var payload = {
            "contents": [
                {
                    "parts": [
                        { "text": promptText }
                    ]
                }
            ]
        };

        var endpoint = "https://generativelanguage.googleapis.com/v1beta/models/" & cfg.model & ":generateContent";
        var httpRes = "";
        try {
            cfhttp( url=endpoint, method="post", timeout="30", charset="utf-8", encodeurl="false", result="httpRes" ){
                cfhttpparam( type="header", name="Content-Type", value="application/json" );
                cfhttpparam( type="header", name="x-goog-api-key", value=cfg.geminiApiKey );
                cfhttpparam( type="body", value=serializeJSON( payload ) );
            }
        } catch( any e ){
            return { "success": false, "error": "Unable to reach the AI service right now. Please try again." };
        }

        var statusCode = val( listFirst( httpRes.statusCode ?: "0", " " ) );
        if( statusCode < 200 || statusCode >= 300 ){
            return { "success": false, "error": "Unable to answer your question right now. Please try again in a moment." };
        }

        try {
            var body = deserializeJSON( httpRes.fileContent );
            var answerText = structKeyExists( body, "candidates" ) && arrayLen( body.candidates )
                ? trim( body.candidates[1].content.parts[1].text )
                : "";
            if( !len( answerText ) ){
                answerText = "Sorry, I don't have information about that right now.";
            }
            return { "success": true, "answer": answerText };
        } catch( any e ){
            return { "success": false, "error": "Unable to process the AI response right now. Please try again." };
        }
    }

}
