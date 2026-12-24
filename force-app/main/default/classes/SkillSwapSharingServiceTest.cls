
@IsTest
private class SkillSwapSharingServiceTest {

    private static User createTestUser(String lastName, String prefix) {

        Id profileId = [
            SELECT ProfileId
            FROM User
            WHERE Id = :UserInfo.getUserId()
        ].ProfileId;

        String uniqueValue =
            String.valueOf(DateTime.now().getTime()) +
            String.valueOf(Crypto.getRandomInteger()).replace('-', '');

        User testUser = new User(
            FirstName = 'Test',
            LastName = lastName,
            Alias = prefix,
            Email = prefix + uniqueValue + '@test.com',
            Username = prefix + uniqueValue + '@test.com',
            ProfileId = profileId,
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            IsActive = true
        );

        insert testUser;
        return testUser;
    }

    @IsTest
    static void testSharingTriggersAndParticipantChanges() {

        User providerOne = createTestUser('ProviderOne', 'provone');
        User providerTwo = createTestUser('ProviderTwo', 'provtwo');

        Id currentUserId = UserInfo.getUserId();

        Skill__c skill = new Skill__c(
            Name = 'Sharing Test Skill',
            Category__c = 'Technology',
            Active__c = true
        );
        insert skill;

        Skill_Offering__c offering = new Skill_Offering__c(
            Skill__c = skill.Id,
            Proficiency_Level__c = 'Advanced',
            Availability__c = 'Weekends',
            Status__c = 'Active',
            OwnerId = providerOne.Id
        );
        insert offering;

        System.Test.startTest();

        // Insert Exchange Request: trigger should create sharing
        Exchange_Request__c request = new Exchange_Request__c(
            Skill_Offering__c = offering.Id,
            Requester__c = currentUserId,
            Provider__c = providerOne.Id,
            Message__c = 'Sharing integration test',
            Status__c = 'Pending',
            Requested_Date__c = System.now()
        );
        insert request;

        // Insert Mentorship Session: trigger should create sharing
        Mentorship_Session__c sessionRecord =
            new Mentorship_Session__c(
                Exchange_Request__c = request.Id,
                Status__c = 'Scheduled'
            );
        insert sessionRecord;

        // Insert Feedback: trigger should create sharing
        Feedback__c feedbackRecord = new Feedback__c(
            Mentorship_Session__c = sessionRecord.Id,
            Reviewer__c = currentUserId,
            Reviewee__c = providerOne.Id,
            Rating__c = 5,
            Comments__c = 'Sharing integration test'
        );
        insert feedbackRecord;

        // Change Exchange Request provider
        request.Provider__c = providerTwo.Id;
        update request;

        // Change Feedback reviewee
        feedbackRecord.Reviewee__c = providerTwo.Id;
        update feedbackRecord;

        System.Test.stopTest();

        // Verify Exchange Request sharing
        List<Exchange_Request__Share> requestShares = [
            SELECT Id, UserOrGroupId, AccessLevel, RowCause
            FROM Exchange_Request__Share
            WHERE ParentId = :request.Id
            AND RowCause = 'Manual'
        ];

        System.assertEquals(
            1,
            requestShares.size(),
            'Only the current provider should have a Manual share.'
        );
        System.assertEquals(providerTwo.Id, requestShares[0].UserOrGroupId);
        System.assertEquals('Read', requestShares[0].AccessLevel);

        // Verify Mentorship Session sharing was synchronized
        List<Mentorship_Session__Share> sessionShares = [
            SELECT Id, UserOrGroupId, AccessLevel, RowCause
            FROM Mentorship_Session__Share
            WHERE ParentId = :sessionRecord.Id
            AND RowCause = 'Manual'
        ];

        System.assertEquals(
            1,
            sessionShares.size(),
            'Session sharing should reflect the updated request participants.'
        );
        System.assertEquals(providerTwo.Id, sessionShares[0].UserOrGroupId);
        System.assertEquals('Read', sessionShares[0].AccessLevel);

        // Verify Feedback sharing was synchronized
        List<Feedback__Share> feedbackShares = [
            SELECT Id, UserOrGroupId, AccessLevel, RowCause
            FROM Feedback__Share
            WHERE ParentId = :feedbackRecord.Id
            AND RowCause = 'Manual'
        ];

        System.assertEquals(
            1,
            feedbackShares.size(),
            'Only the current reviewee should have a Manual share.'
        );
        System.assertEquals(providerTwo.Id, feedbackShares[0].UserOrGroupId);
        System.assertEquals('Read', feedbackShares[0].AccessLevel);
    }
}
