
public without sharing class FeedbackCategorizationScheduler
    implements Schedulable {

    public void execute(SchedulableContext context) {

        Database.executeBatch(
            new FeedbackCategorizationBatch(),
            200
        );

        System.debug(
            'Weekly Feedback Categorization Batch started.'
        );
    }
}
