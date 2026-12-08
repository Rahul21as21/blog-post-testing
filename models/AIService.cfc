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

    public struct function generatePostQuiz( required string title, required string content, string category = "General" ){
        var cleanTitle = trim( arguments.title );
        var cleanContent = trim( reReplace( arguments.content, "<[^>]*>", " ", "all" ) );
        cleanContent = reReplace( cleanContent, "\s+", " ", "all" );
        var words = len( cleanContent ) ? listToArray( cleanContent, " " ) : [];
        var isLongArticle = ( arrayLen( words ) >= 250 || len( cleanContent ) >= 1500 );
        var targetCount = isLongArticle ? 5 : 3;
        var difficultyPlan = isLongArticle
            ? [ "Easy", "Easy", "Medium", "Hard", "Extreme Hard" ]
            : [ "Easy", "Medium", "Hard" ];
        var tierInstruction = isLongArticle
            ? "5 questions with exact difficulty progression: 2 Easy, 1 Medium, 1 Hard, 1 Extreme Hard."
            : "3 questions with exact difficulty progression: 1 Easy, 1 Medium, 1 Hard.";
        var cfg = getConfig();

        if( len( cfg.geminiApiKey ) ){
            var promptText = "Create " & tierInstruction & " "
                & "STRICT RULES: "
                & "1) Base EVERY question on specific details, concepts, workflows, or reasoning from ACROSS the ENTIRE blog content (beginning, middle, and ending) so only someone who read the full article can answer. "
                & "2) Do NOT ask about the blog title, the category name, or just the first sentence. "
                & "3) Make distractors plausible and realistic (real-world technical/conceptual quiz style). "
                & "4) Return ONLY a valid JSON object with key ""questions"" containing an array of " & targetCount & " objects, each with: "
                & """question"" (string), ""difficulty"" (""Easy"" | ""Medium"" | ""Hard"" | ""Extreme Hard""), ""options"" (array of exactly 4 short answer strings), ""correctIndex"" (integer 0-3), and ""explanation"" (1 short sentence). "
                & "Do not wrap in markdown code fences." & chr(10) & chr(10)
                & "FULL ARTICLE CONTENT:" & chr(10) & left( cleanContent, 6000 );

            var payload = {
                "contents": [ { "parts": [ { "text": promptText } ] } ]
            };
            var endpoint = "https://generativelanguage.googleapis.com/v1beta/models/" & cfg.model & ":generateContent";
            var httpRes = "";
            try {
                cfhttp( url=endpoint, method="post", timeout="25", charset="utf-8", encodeurl="false", result="httpRes" ){
                    cfhttpparam( type="header", name="Content-Type", value="application/json" );
                    cfhttpparam( type="header", name="x-goog-api-key", value=cfg.geminiApiKey );
                    cfhttpparam( type="body", value=serializeJSON( payload ) );
                }
                var statusCode = val( listFirst( httpRes.statusCode ?: "0", " " ) );
                if( statusCode >= 200 && statusCode < 300 ){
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
                    var parsed = deserializeJSON( rawText );
                    if( isStruct( parsed ) && structKeyExists( parsed, "questions" ) && isArray( parsed.questions ) && arrayLen( parsed.questions ) >= targetCount ){
                        var normalized = [];
                        for( var i = 1; i <= targetCount; i++ ){
                            var item = parsed.questions[ i ];
                            if( isStruct( item ) && structKeyExists( item, "question" ) && structKeyExists( item, "options" ) && isArray( item.options ) && arrayLen( item.options ) >= 4 ){
                                arrayAppend( normalized, {
                                    "question": trim( item.question ),
                                    "difficulty": trim( item.difficulty ?: difficultyPlan[ i ] ),
                                    "options": [ trim( item.options[1] ), trim( item.options[2] ), trim( item.options[3] ), trim( item.options[4] ) ],
                                    "correctIndex": min( 3, max( 0, int( val( item.correctIndex ?: 0 ) ) ) ),
                                    "explanation": trim( item.explanation ?: "Verified from the full article." )
                                } );
                            }
                        }
                        if( arrayLen( normalized ) == targetCount ){
                            return { "success": true, "questions": normalized, "source": "ai" };
                        }
                    }
                }
            } catch( any e ){}
        }

        // Content-wide deterministic fallback (beginning, middle, ending — no category or title-only questions)
        var sentences = reMatch( "[^.!?]+[.!?]?", cleanContent );
        var cleanSentences = [];
        for( var s in sentences ){
            var st = trim( s );
            if( len( st ) >= 20 ){
                arrayAppend( cleanSentences, left( st, 120 ) );
            }
        }
        if( !arrayLen( cleanSentences ) ){
            arrayAppend( cleanSentences, left( cleanContent, 120 ) );
        }

        var sCount = arrayLen( cleanSentences );
        var midIdx = max( 1, int( ceiling( sCount / 2 ) ) );
        var endIdx = sCount;
        var q1Snippet = cleanSentences[ 1 ];
        var q2Snippet = cleanSentences[ min( sCount, max( 1, midIdx ) ) ];
        var q3Snippet = cleanSentences[ endIdx ];

        var fallbackQuestions = [
            {
                "question": "Which point is explained in the opening section of the article?",
                "difficulty": difficultyPlan[ 1 ],
                "options": [
                    q1Snippet,
                    "All client-side state must be stored in unencrypted browser cookies.",
                    "Database schemas should never use primary keys or indexes.",
                    "Static HTML files replace all backend server logic."
                ],
                "correctIndex": 0,
                "explanation": "The opening section directly covers: " & q1Snippet
            },
            {
                "question": "Which concept or detail is discussed in the middle of the article?",
                "difficulty": difficultyPlan[ 2 ],
                "options": [
                    "Disabling all network requests guarantees faster user authentication.",
                    q2Snippet,
                    "Hardcoding production passwords inside public views is recommended.",
                    "Browser DevTools cannot inspect AJAX responses."
                ],
                "correctIndex": 1,
                "explanation": "In the middle of the article, the author explains: " & q2Snippet
            },
            {
                "question": "Based on the concluding part of the article, which takeaway is accurate?",
                "difficulty": difficultyPlan[ 3 ],
                "options": [
                    "Errors should be silently ignored without logging or user feedback.",
                    "Deleting production tables is the only way to test migrations.",
                    q3Snippet,
                    "External third-party scripts should bypass all input validation."
                ],
                "correctIndex": 2,
                "explanation": "Toward the end of the article, it concludes with: " & q3Snippet
            }
        ];

        if( targetCount == 5 ){
            arrayInsertAt( fallbackQuestions, 2, {
                "question": "Which practical detail appears early in the article's walkthrough?",
                "difficulty": "Easy",
                "options": [
                    cleanSentences[ min( sCount, 2 ) ],
                    "Using global mutable variables for every HTTP request is best practice.",
                    "Skipping parameter binding prevents SQL syntax checks.",
                    "Caching error pages permanently speeds up debugging."
                ],
                "correctIndex": 0,
                "explanation": "Early in the article, it notes: " & cleanSentences[ min( sCount, 2 ) ]
            } );
            arrayAppend( fallbackQuestions, {
                "question": "Synthesizing the full article (" & arrayLen( words ) & " words), which combination of ideas is actually supported by the text?",
                "difficulty": "Extreme Hard",
                "options": [
                    "Both the core concept (" & left( q1Snippet, 45 ) & "...) and its later detail (" & left( q3Snippet, 45 ) & "...)",
                    "Replacing relational databases with plain text files in production",
                    "Eliminating all server-side validation in favor of CSS rules",
                    "Preventing authenticated sessions from persisting across reloads"
                ],
                "correctIndex": 0,
                "explanation": "Reading the full article connects both the opening idea and the concluding detail."
            } );
        }

        return { "success": true, "questions": fallbackQuestions, "source": "fallback" };
    }

}
