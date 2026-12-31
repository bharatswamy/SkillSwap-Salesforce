
trigger FeedbackTrigger on Feedback__c (
    after insert,
    after update
) {
    if (Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate)) {

        // Existing Level 1 sharing functionality
        SkillSwapSharingService.shareFeedback(Trigger.new);

        // Publish event only when a new Feedback record is inserted
        if (Trigger.isInsert) {
            FeedbackEventPublisher.publishFeedbackSubmitted(
                Trigger.new
            );
        }
    }
}
