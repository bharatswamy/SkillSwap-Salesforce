
public without sharing class FeedbackCategorizationBatch
    implements Database.Batchable<sObject> {

    // Step 1: Fetch records using QueryLocator
    public Database.QueryLocator start(
        Database.BatchableContext context
    ) {
        return Database.getQueryLocator([
            SELECT Id, Rating__c, Feedback_Category__c
            FROM Feedback__c
            WHERE Rating__c != null
        ]);
    }

    // Step 2: Process records in batches
    public void execute(
        Database.BatchableContext context,
        List<sObject> scope
    ) {
        List<Feedback__c> recordsToUpdate =
            new List<Feedback__c>();

        for (sObject recordItem : scope) {

            Feedback__c feedback = (Feedback__c) recordItem;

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
                            'Batch categorization failed: ' +
                            error.getMessage()
                        );
                    }
                }
            }
        }
    }

    // Step 3: Finish processing
    public void finish(Database.BatchableContext context) {
        System.debug(
            'Feedback Categorization Batch completed.'
        );
    }
}
