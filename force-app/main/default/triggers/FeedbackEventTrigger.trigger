trigger FeedbackEventTrigger on Feedback_Submitted__e (
    after insert
) {
    Set<Id> feedbackIds = new Set<Id>();

    for (Feedback_Submitted__e eventRecord : Trigger.new) {

        if (String.isNotBlank(eventRecord.Feedback_Record_Id__c)) {
            try {
                feedbackIds.add(
                    Id.valueOf(eventRecord.Feedback_Record_Id__c)
                );
            } catch (Exception ex) {
                System.debug(
                    LoggingLevel.ERROR,
                    'Invalid Feedback Record Id: ' +
                    eventRecord.Feedback_Record_Id__c
                );
            }
        }
    }

    if (!feedbackIds.isEmpty()) {
        System.enqueueJob(
            new FeedbackCategorizationQueueable(feedbackIds)
        );
    }
}