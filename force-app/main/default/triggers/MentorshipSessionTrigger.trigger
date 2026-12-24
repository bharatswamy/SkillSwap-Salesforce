
trigger MentorshipSessionTrigger on Mentorship_Session__c (
    after insert,
    after update
) {
    if (Trigger.isAfter && (Trigger.isInsert || Trigger.isUpdate)) {
        SkillSwapSharingService.shareMentorshipSessions(Trigger.new);
    }
}
