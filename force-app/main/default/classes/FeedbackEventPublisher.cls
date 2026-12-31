public with sharing class FeedbackEventPublisher {

    public static void publishFeedbackSubmitted(
        List<Feedback__c> feedbackRecords
    ) {
        List<Feedback_Submitted__e> events =
            new List<Feedback_Submitted__e>();

        for (Feedback__c feedback : feedbackRecords) {
            if (feedback.Id != null) {
                events.add(new Feedback_Submitted__e(
                    Feedback_Record_Id__c =
                        String.valueOf(feedback.Id)
                ));
            }
        }

        if (events.isEmpty()) {
            return;
        }

        Database.SaveResult[] results = EventBus.publish(events);

        for (Integer i = 0; i < results.size(); i++) {
            if (!results[i].isSuccess()) {
                for (Database.Error error : results[i].getErrors()) {
                    System.debug(
                        LoggingLevel.ERROR,
                        'Feedback event publishing failed: ' +
                        error.getMessage()
                    );
                }
            }
        }
    }
}