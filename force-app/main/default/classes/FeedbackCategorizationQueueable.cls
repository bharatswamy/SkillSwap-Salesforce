public without sharing class FeedbackCategorizationQueueable
    implements Queueable {

    private Set<Id> feedbackIds;

    public FeedbackCategorizationQueueable(Set<Id> feedbackIds) {
        this.feedbackIds = feedbackIds;
    }

    public void execute(QueueableContext context) {

        if (feedbackIds == null || feedbackIds.isEmpty()) {
            return;
        }

        List<Feedback__c> feedbackRecords = [
            SELECT Id, Rating__c, Feedback_Category__c
            FROM Feedback__c
            WHERE Id IN :feedbackIds
        ];

        List<Feedback__c> recordsToUpdate =
            new List<Feedback__c>();

        for (Feedback__c feedback : feedbackRecords) {

            if (feedback.Rating__c == null) {
                continue;
            }

            String category;

            if (feedback.Rating__c >= 4) {
                category = 'Positive';
            } else if (feedback.Rating__c == 3) {
                category = 'Neutral';
            } else {
                category = 'Needs Improvement';
            }

            if (feedback.Feedback_Category__c != category) {
                recordsToUpdate.add(new Feedback__c(
                    Id = feedback.Id,
                    Feedback_Category__c = category
                ));
            }
        }

        if (!recordsToUpdate.isEmpty()) {
            Database.SaveResult[] results =
                Database.update(recordsToUpdate, false);

            for (Database.SaveResult result : results) {
                if (!result.isSuccess()) {
                    for (Database.Error error : result.getErrors()) {
                        System.debug(
                            LoggingLevel.ERROR,
                            'Feedback categorization failed: ' +
                            error.getMessage()
                        );
                    }
                }
            }
        }
    }
}