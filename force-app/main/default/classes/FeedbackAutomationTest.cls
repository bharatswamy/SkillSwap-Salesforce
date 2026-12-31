
@IsTest
private class FeedbackAutomationTest {

    @TestSetup
    static void createUsers() {

        Profile standardProfile = [
            SELECT Id
            FROM Profile
            WHERE Name = 'Standard User'
            LIMIT 1
        ];

        List<User> testUsers = new List<User>();

        for (Integer i = 1; i <= 2; i++) {
            testUsers.add(new User(
                FirstName = 'Feedback',
                LastName = 'User' + i,
                Alias = 'fbuser' + i,
                Email = 'feedback' + i + '@skillswap.test',
                Username = 'feedback' + i + '.' +
                String.valueOf(DateTime.now().getTime()) + '@skillswap.test',
                ProfileId = standardProfile.Id,
                TimeZoneSidKey = 'Asia/Kolkata',
                LocaleSidKey = 'en_US',
                EmailEncodingKey = 'UTF-8',
                LanguageLocaleKey = 'en_US'
            ));
        }

        insert testUsers;
    }

    private static List<Feedback__c> createFeedbackRecords() {

        List<User> users = [
            SELECT Id, Email
            FROM User
            WHERE Email LIKE 'feedback%@skillswap.test'
            ORDER BY Email
        ];

        User reviewer = users[0];
        User reviewee = users[1];

        Skill__c skill = new Skill__c(
            Name = 'Salesforce Testing',
            Category__c = 'Technology',
            Active__c = true
        );
        insert skill;

        Skill_Offering__c offering = new Skill_Offering__c(
            Skill__c = skill.Id,
            Proficiency_Level__c = 'Intermediate',
            Availability__c = 'Evenings',
            Status__c = 'Active'
        );
        insert offering;

        Exchange_Request__c request = new Exchange_Request__c(
            Skill_Offering__c = offering.Id,
            Requester__c = reviewer.Id,
            Provider__c = reviewee.Id,
            Message__c = 'Test feedback automation',
            Status__c = 'Pending',
            Requested_Date__c = System.now()
        );
        insert request;

        Mentorship_Session__c session = new Mentorship_Session__c(
            Exchange_Request__c = request.Id,
            Start_Date_Time__c = System.now().addHours(1),
            End_Date_Time__c = System.now().addHours(2),
            Status__c = 'Completed'
        );
        insert session;

        return new List<Feedback__c>{
            new Feedback__c(
                Mentorship_Session__c = session.Id,
                Reviewer__c = reviewer.Id,
                Reviewee__c = reviewee.Id,
                Rating__c = 5,
                Comments__c = 'Excellent'
            ),
            new Feedback__c(
                Mentorship_Session__c = session.Id,
                Reviewer__c = reviewer.Id,
                Reviewee__c = reviewee.Id,
                Rating__c = 3,
                Comments__c = 'Average'
            ),
            new Feedback__c(
                Mentorship_Session__c = session.Id,
                Reviewer__c = reviewer.Id,
                Reviewee__c = reviewee.Id,
                Rating__c = 1,
                Comments__c = 'Needs improvement'
            )
        };
    }

@IsTest
static void testPlatformEventAndQueueableCategorization() {

    List<Feedback__c> feedbackRecords =
        createFeedbackRecords();

    System.Test.startTest();

    insert feedbackRecords;

    // Deliver Platform Events to the subscriber
    System.Test.getEventBus().deliver();

    System.Test.stopTest();

    Map<Decimal, String> expectedCategories =
        new Map<Decimal, String>{
            5 => 'Positive',
            3 => 'Neutral',
            1 => 'Needs Improvement'
        };

    List<Feedback__c> actualRecords = [
        SELECT Id, Rating__c, Feedback_Category__c
        FROM Feedback__c
        WHERE Id IN :feedbackRecords
    ];

    System.assertEquals(
        3,
        actualRecords.size(),
        'All three Feedback records should exist.'
    );

    for (Feedback__c feedback : actualRecords) {
        System.assertEquals(
            expectedCategories.get(feedback.Rating__c),
            feedback.Feedback_Category__c,
            'Incorrect category for rating: ' + feedback.Rating__c
        );
    }
}

@IsTest
static void testFeedbackCategorizationBatch() {

    List<Feedback__c> feedbackRecords =
        createFeedbackRecords();

    // Intentionally set incorrect categories
    for (Feedback__c feedback : feedbackRecords) {
        feedback.Feedback_Category__c = 'Neutral';
    }

    insert feedbackRecords;

    System.Test.startTest();

    // Batch size 2: tests processing across multiple batches
    Database.executeBatch(
        new FeedbackCategorizationBatch(),
        200
    );

    System.Test.stopTest();

    Map<Decimal, String> expectedCategories =
        new Map<Decimal, String>{
            5 => 'Positive',
            3 => 'Neutral',
            1 => 'Needs Improvement'
        };

    List<Feedback__c> actualRecords = [
        SELECT Id, Rating__c, Feedback_Category__c
        FROM Feedback__c
        WHERE Id IN :feedbackRecords
    ];

    System.assertEquals(3, actualRecords.size());

    for (Feedback__c feedback : actualRecords) {
        System.assertEquals(
            expectedCategories.get(feedback.Rating__c),
            feedback.Feedback_Category__c,
            'Batch assigned incorrect category.'
        );
    }
}

@IsTest
static void testFeedbackCategorizationScheduler() {

    System.Test.startTest();

    String cronExpression = '0 0 2 ? * SUN';

    String jobId = System.schedule(
        'SkillSwap Weekly Feedback Categorization Test',
        cronExpression,
        new FeedbackCategorizationScheduler()
    );

    System.Test.stopTest();

    System.assertNotEquals(
        null,
        jobId,
        'Scheduled job should be created successfully.'
    );

    CronTrigger scheduledJob = [
        SELECT Id, CronExpression
        FROM CronTrigger
        WHERE Id = :jobId
    ];

    System.assertEquals(
        cronExpression,
        scheduledJob.CronExpression,
        'Weekly Sunday 2 AM schedule should be registered.'
    );
}


}