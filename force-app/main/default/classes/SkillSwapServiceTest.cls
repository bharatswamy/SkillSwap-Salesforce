
@IsTest(SeeAllData=false)
private class SkillSwapServiceTest {

    // Create test users
    @TestSetup
    static void setupTestUsers() {

        Id profileId = [
            SELECT ProfileId
            FROM User
            WHERE Id = :UserInfo.getUserId()
        ].ProfileId;

        String uniqueValue =
            String.valueOf(DateTime.now().getTime());

        User provider = new User(
            FirstName = 'Test',
            LastName = 'Provider',
            Alias = 'tprov',
            Email = 'provider' + uniqueValue + '@test.com',
            Username = 'provider' + uniqueValue + '@test.com',
            ProfileId = profileId,
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            IsActive = true
        );

        User otherRequester = new User(
            FirstName = 'Other',
            LastName = 'Requester',
            Alias = 'oreq',
            Email = 'requester' + uniqueValue + '@test.com',
            Username = 'requester' + uniqueValue + '@test.com',
            ProfileId = profileId,
            TimeZoneSidKey = 'Asia/Kolkata',
            LocaleSidKey = 'en_US',
            EmailEncodingKey = 'UTF-8',
            LanguageLocaleKey = 'en_US',
            IsActive = true
        );

        insert new List<User>{ provider, otherRequester };
    }


    // Test 1: Get only logged-in user's requests
    @IsTest
    static void testGetMyExchangeRequests() {

        User currentUser = [
            SELECT Id
            FROM User
            WHERE Id = :UserInfo.getUserId()
        ];

        User provider = [
            SELECT Id
            FROM User
            WHERE Alias = 'tprov'
            LIMIT 1
        ];

        User otherRequester = [
            SELECT Id
            FROM User
            WHERE Alias = 'oreq'
            LIMIT 1
        ];

        System.runAs(currentUser) {

            Skill__c skill = new Skill__c(
                Name = 'Test Salesforce Skill',
                Category__c = 'Technology',
                Active__c = true
            );

            insert skill;

            Skill_Offering__c offering =
                new Skill_Offering__c(
                    Skill__c = skill.Id,
                    Proficiency_Level__c = 'Advanced',
                    Availability__c = 'Weekends',
                    Status__c = 'Active',
                    OwnerId = provider.Id
                );

            insert offering;

            Exchange_Request__c myRequest =
                new Exchange_Request__c(
                    Skill_Offering__c = offering.Id,
                    Requester__c = currentUser.Id,
                    Message__c = 'I want to learn Salesforce.',
                    Status__c = 'Pending',
                    Requested_Date__c = System.now()
                );

            Exchange_Request__c otherRequest =
                new Exchange_Request__c(
                    Skill_Offering__c = offering.Id,
                    Requester__c = otherRequester.Id,
                    Message__c = 'I want to learn Apex.',
                    Status__c = 'Pending',
                    Requested_Date__c = System.now()
                );

            insert new List<Exchange_Request__c>{
                myRequest,
                otherRequest
            };

            System.Test.startTest();

            List<Exchange_Request__c> results =
                SkillSwapService.getMyExchangeRequests();

            System.Test.stopTest();

            System.assertEquals(
                1,
                results.size(),
                'Only the logged-in user request should be returned.'
            );

            System.assertEquals(
                currentUser.Id,
                results[0].Requester__c,
                'Returned request must belong to the logged-in user.'
            );

            System.assertEquals(
                provider.Id,
                results[0].Provider__c,
                'Provider should be populated from the offering owner.'
            );

            System.assertEquals(
                offering.Id,
                results[0].Skill_Offering__c,
                'Correct Skill Offering should be returned.'
            );
        }
    }


    // Test 2: Empty result when user has no requests
    @IsTest
    static void testNoExchangeRequests() {

        System.Test.startTest();

        List<Exchange_Request__c> results =
            SkillSwapService.getMyExchangeRequests();

        System.Test.stopTest();

        System.assertEquals(
            0,
            results.size(),
            'An empty list should be returned when no requests exist.'
        );
    }

@IsTest
static void testGetMyMentorshipSessions() {

    User currentUser = [
        SELECT Id
        FROM User
        WHERE Id = :UserInfo.getUserId()
    ];

    User provider = [
        SELECT Id
        FROM User
        WHERE Alias = 'tprov'
        LIMIT 1
    ];

    System.runAs(currentUser) {

        Skill__c skill = new Skill__c(
            Name = 'Test Mentorship Skill',
            Category__c = 'Technology',
            Active__c = true
        );
        insert skill;

        Skill_Offering__c offering = new Skill_Offering__c(
            Skill__c = skill.Id,
            Proficiency_Level__c = 'Advanced',
            Availability__c = 'Weekends',
            Status__c = 'Active',
            OwnerId = provider.Id
        );
        insert offering;

        Exchange_Request__c request = new Exchange_Request__c(
            Skill_Offering__c = offering.Id,
            Requester__c = currentUser.Id,
            Provider__c = provider.Id,
            Message__c = 'I want to learn Salesforce.',
            Status__c = 'Accepted',
            Requested_Date__c = System.now()
        );
        insert request;

        Mentorship_Session__c sessionRecord =
            new Mentorship_Session__c(
                Exchange_Request__c = request.Id,
                Start_Date_Time__c = DateTime.newInstance(2030, 5, 10, 10, 0, 0),
                End_Date_Time__c = DateTime.newInstance(2030, 5, 10, 11, 0, 0),
                Status__c = 'Scheduled'
            );
        insert sessionRecord;

        System.Test.startTest();

        List<Mentorship_Session__c> results =
            SkillSwapService.getMyMentorshipSessions();

        System.Test.stopTest();

        System.assertEquals(
            1,
            results.size(),
            'Logged-in user should see their mentorship session.'
        );

        System.assertEquals(
            sessionRecord.Id,
            results[0].Id,
            'Correct mentorship session should be returned.'
        );

        System.assertEquals(
            'Scheduled',
            results[0].Status__c,
            'Session status should be returned correctly.'
        );
    }
}

@IsTest
static void testGetCompletedSessionsForFeedback() {

    User currentUser = [
        SELECT Id
        FROM User
        WHERE Id = :UserInfo.getUserId()
    ];

    User provider = [
        SELECT Id
        FROM User
        WHERE Alias = 'tprov'
        LIMIT 1
    ];

    System.runAs(currentUser) {

        Skill__c skill = new Skill__c(
            Name = 'Feedback Test Skill',
            Category__c = 'Technology',
            Active__c = true
        );
        insert skill;

        Skill_Offering__c offering = new Skill_Offering__c(
            Skill__c = skill.Id,
            Proficiency_Level__c = 'Advanced',
            Availability__c = 'Weekends',
            Status__c = 'Active',
            OwnerId = provider.Id
        );
        insert offering;

        Exchange_Request__c request = new Exchange_Request__c(
            Skill_Offering__c = offering.Id,
            Requester__c = currentUser.Id,
            Provider__c = provider.Id,
            Message__c = 'Feedback test request',
            Status__c = 'Completed',
            Requested_Date__c = System.now()
        );
        insert request;

        Mentorship_Session__c sessionRecord =
            new Mentorship_Session__c(
                Exchange_Request__c = request.Id,
                Start_Date_Time__c =
                    DateTime.newInstance(2030, 5, 10, 10, 0, 0),
                End_Date_Time__c =
                    DateTime.newInstance(2030, 5, 10, 11, 0, 0),
                Status__c = 'Completed'
            );
        insert sessionRecord;

        System.Test.startTest();

        List<Mentorship_Session__c> eligibleSessions =
            SkillSwapService.getCompletedSessionsForFeedback();

        System.Test.stopTest();

        System.assertEquals(
            1,
            eligibleSessions.size(),
            'Completed session without feedback should be eligible.'
        );

        System.assertEquals(
            sessionRecord.Id,
            eligibleSessions[0].Id,
            'Correct session should be returned.'
        );

        Feedback__c feedbackRecord = new Feedback__c(
            Mentorship_Session__c = sessionRecord.Id,
            Reviewer__c = currentUser.Id,
            Reviewee__c = provider.Id,
            Rating__c = 5,
            Comments__c = 'Excellent mentorship session.'
        );
        insert feedbackRecord;

        List<Mentorship_Session__c> remainingSessions =
            SkillSwapService.getCompletedSessionsForFeedback();

        System.assertEquals(
            0,
            remainingSessions.size(),
            'Already reviewed session should not appear again.'
        );
    }
}


    // Test 5: Get all Active Skill Offerings
    @IsTest
    static void testGetActiveSkillOfferings() {

        Skill__c skill = new Skill__c(
            Name = 'Salesforce Development',
            Category__c = 'Technology',
            Active__c = true
        );
        insert skill;

        Skill_Offering__c offering = new Skill_Offering__c(
            Skill__c = skill.Id,
            Proficiency_Level__c = 'Advanced',
            Availability__c = 'Weekends',
            Status__c = 'Active'
        );
        insert offering;

        System.Test.startTest();

        List<Skill_Offering__c> results =
            SkillSwapService.getActiveSkillOfferings();

        System.Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals(offering.Id, results[0].Id);
        System.assertEquals('Active', results[0].Status__c);
    }


    // Test 6: Get Active Skill Offerings by Category
    @IsTest
    static void testGetActiveSkillOfferingsByCategory() {

        Skill__c techSkill = new Skill__c(
            Name = 'Apex Development',
            Category__c = 'Technology',
            Active__c = true
        );

        Skill__c designSkill = new Skill__c(
            Name = 'UI Design',
            Category__c = 'Design',
            Active__c = true
        );

        insert new List<Skill__c>{ techSkill, designSkill };

        Skill_Offering__c techOffering = new Skill_Offering__c(
            Skill__c = techSkill.Id,
            Proficiency_Level__c = 'Advanced',
            Availability__c = 'Weekends',
            Status__c = 'Active'
        );

        Skill_Offering__c designOffering = new Skill_Offering__c(
            Skill__c = designSkill.Id,
            Proficiency_Level__c = 'Intermediate',
            Availability__c = 'Evenings',
            Status__c = 'Active'
        );

        insert new List<Skill_Offering__c>{
            techOffering,
            designOffering
        };

        System.Test.startTest();

        // Technology category filter
        List<Skill_Offering__c> techResults =
            SkillSwapService.getActiveSkillOfferingsByCategory(
                'Technology'
            );

        // Blank category should return all active offerings
        List<Skill_Offering__c> allResults =
            SkillSwapService.getActiveSkillOfferingsByCategory('');

        System.Test.stopTest();

        System.assertEquals(1, techResults.size());
        System.assertEquals(2, allResults.size());
    }


    // Test 7: Search Skills using SOSL
    @IsTest
    static void testSearchSkills() {

        // Blank search should return an empty list
        List<Skill__c> blankResults =
            SkillSwapService.searchSkills('');

        System.assertEquals(0, blankResults.size());

        Skill__c skill = new Skill__c(
            Name = 'Salesforce Apex',
            Category__c = 'Technology',
            Description__c = 'Learn Salesforce development',
            Active__c = true
        );
        insert skill;

        // Provide a predictable SOSL search result
        System.Test.setFixedSearchResults(new List<Id>{ skill.Id });

        System.Test.startTest();

        List<Skill__c> results =
            SkillSwapService.searchSkills('Salesforce');

        System.Test.stopTest();

        System.assertEquals(1, results.size());
        System.assertEquals(skill.Id, results[0].Id);
        System.assertEquals('Salesforce Apex', results[0].Name);
    }

}
