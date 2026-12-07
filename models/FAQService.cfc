component singleton {
    property name="faqDAO" inject="DAO.faq";

    public string function saveQuestion( string userId = "", string username = "", required string question, required string answer ){
        return faqDAO.saveQuestion( argumentCollection = arguments );
    }

    public query function listQuestions(){
        return faqDAO.listQuestions();
    }
}
