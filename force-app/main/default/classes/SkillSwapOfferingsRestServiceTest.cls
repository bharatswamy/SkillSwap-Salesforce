
@IsTest
private class SkillSwapOfferingsRestServiceTest {

    @TestSetup
    static void createTestData() {

        Skill__c skill = new Skill__c(
            Name = 'Salesforce Development',
            Category__c = 'Technology',
            Active__c = true
        );
        insert skill;

        List<Skill_Offering__c> offerings =
            new List<Skill_Offering__c>();

        offerings.add(new Skill_Offering__c(
            Skill__c = skill.Id,
            Proficiency_Level__c = 'Advanced',
            Availability__c = 'Weekends',
            Status__c = 'Active'
        ));

        offerings.add(new Skill_Offering__c(
            Skill__c = skill.Id,
            Proficiency_Level__c = 'Beginner',
            Availability__c = 'Evenings',
            Status__c = 'Draft'
        ));

        insert offerings;
    }

    @IsTest
    static void testGetActiveOfferings() {

        RestRequest request = new RestRequest();
        request.requestURI =
            '/services/apexrest/skillswap/offerings';
        request.httpMethod = 'GET';

        RestContext.request = request;
        RestContext.response = new RestResponse();

        System.Test.startTest();

        SkillSwapOfferingsRestService.getActiveOfferings();

        System.Test.stopTest();

        RestResponse response = RestContext.response;

        System.assertEquals(
            200,
            response.statusCode,
            'API should return HTTP 200.'
        );

        Map<String, Object> result =
            (Map<String, Object>) JSON.deserializeUntyped(
                response.responseBody.toString()
            );

        System.assertEquals(true, result.get('success'));
        System.assertEquals(1, result.get('count'));

        List<Object> data = (List<Object>) result.get('data');

        System.assertEquals(
            1,
            data.size(),
            'Only Active offerings should be returned.'
        );
    }

    @IsTest
    static void testNoActiveOfferings() {

        delete [
            SELECT Id
            FROM Skill_Offering__c
            WHERE Status__c = 'Active'
        ];

        RestRequest request = new RestRequest();
        request.requestURI =
            '/services/apexrest/skillswap/offerings';
        request.httpMethod = 'GET';

        RestContext.request = request;
        RestContext.response = new RestResponse();

        System.Test.startTest();

        SkillSwapOfferingsRestService.getActiveOfferings();

        System.Test.stopTest();

        Map<String, Object> result =
            (Map<String, Object>) JSON.deserializeUntyped(
                RestContext.response.responseBody.toString()
            );

        System.assertEquals(200, RestContext.response.statusCode);
        System.assertEquals(0, result.get('count'));
    }
}
