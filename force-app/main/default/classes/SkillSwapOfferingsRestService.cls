@RestResource(urlMapping='/skillswap/offerings/*')
global with sharing class SkillSwapOfferingsRestService {

    @HttpGet
    global static void getActiveOfferings() {

        RestResponse response = RestContext.response;

        try {

            List<Skill_Offering__c> offerings = [
                SELECT Id,
                       Name,
                       Skill__r.Name,
                       Skill__r.Category__c,
                       Proficiency_Level__c,
                       Availability__c,
                       Status__c
                FROM Skill_Offering__c
                WHERE Status__c = 'Active'
                WITH USER_MODE
                ORDER BY CreatedDate DESC
            ];

            Map<String, Object> result =
                new Map<String, Object>{
                    'success' => true,
                    'count' => offerings.size(),
                    'data' => offerings
                };

            response.statusCode = 200;
            response.addHeader(
                'Content-Type',
                'application/json'
            );
            response.responseBody =
                Blob.valueOf(JSON.serialize(result));

        } catch (Exception ex) {

            response.statusCode = 500;
            response.addHeader(
                'Content-Type',
                'application/json'
            );

            response.responseBody = Blob.valueOf(
                JSON.serialize(
                    new Map<String, Object>{
                        'success' => false,
                        'message' => 'Unable to retrieve Skill Offerings.'
                    }
                )
            );
        }
    }
}
