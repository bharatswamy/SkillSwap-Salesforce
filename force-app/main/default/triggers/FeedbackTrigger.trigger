
trigger FeedbackTrigger on Feedback__c (
    after insert,
    after update
) {
    if (Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate)) {
        SkillSwapSharingService.shareFeedback(Trigger.new);
    }
}
