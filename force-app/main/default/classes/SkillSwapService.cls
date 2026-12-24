
public with sharing class SkillSwapService {

    // 1. Get all Active Skill Offerings
    @AuraEnabled(cacheable=true)
    public static List<Skill_Offering__c> getActiveSkillOfferings() {

        List<Skill_Offering__c> offerings = [
            SELECT Id,
                   Name,
                   Skill__c,
                   Skill__r.Name,
                   Skill__r.Category__c,
                   Proficiency_Level__c,
                   Availability__c,
                   Status__c,
                   OwnerId,
                   Owner.Name
            FROM Skill_Offering__c
            WHERE Status__c = 'Active'
            WITH USER_MODE
            ORDER BY CreatedDate DESC
            LIMIT 100
        ];

        return offerings;
    }


    // 2. Get Active Skill Offerings by Category
    @AuraEnabled(cacheable=true)
    public static List<Skill_Offering__c> getActiveSkillOfferingsByCategory(
        String category
    ) {

        if (String.isBlank(category)) {
            return getActiveSkillOfferings();
        }

        List<Skill_Offering__c> offerings = [
            SELECT Id,
                   Name,
                   Skill__c,
                   Skill__r.Name,
                   Skill__r.Category__c,
                   Proficiency_Level__c,
                   Availability__c,
                   Status__c,
                   OwnerId,
                   Owner.Name
            FROM Skill_Offering__c
            WHERE Status__c = 'Active'
            AND Skill__r.Category__c = :category
            WITH USER_MODE
            ORDER BY CreatedDate DESC
            LIMIT 100
        ];

        return offerings;
    }


    // 3. Search Skills using SOSL
    @AuraEnabled(cacheable=true)
    public static List<Skill__c> searchSkills(String searchTerm) {

        List<Skill__c> skills = new List<Skill__c>();

        if (String.isBlank(searchTerm)) {
            return skills;
        }

        String searchKey = searchTerm.trim() + '*';

        List<List<SObject>> searchResults = [
            FIND :searchKey IN ALL FIELDS
            RETURNING Skill__c(
                Id,
                Name,
                Category__c,
                Description__c
                WHERE Active__c = true
                LIMIT 50
            )
            WITH USER_MODE
        ];

        for (SObject record : searchResults[0]) {
            skills.add((Skill__c) record);
        }

        return skills;
    }


    // 4. Get Exchange Requests of Logged-in User
    @AuraEnabled(cacheable=true)
    public static List<Exchange_Request__c> getMyExchangeRequests() {

        List<Exchange_Request__c> requests = [
            SELECT Id,
                   Name,
                   Skill_Offering__c,
                   Skill_Offering__r.Name,
                   Skill_Offering__r.Skill__r.Name,
                   Provider__c,
                   Provider__r.Name,
                   Requester__c,
                   Status__c,
                   Requested_Date__c,
                   Message__c
            FROM Exchange_Request__c
            WHERE Requester__c = :UserInfo.getUserId()
            WITH USER_MODE
            ORDER BY Requested_Date__c DESC
            LIMIT 100
        ];

        return requests;
    }


    // 5. Get Mentorship Sessions of Logged-in User
    @AuraEnabled(cacheable=true)
    public static List<Mentorship_Session__c> getMyMentorshipSessions() {

        List<Mentorship_Session__c> sessions = [
            SELECT Id,
                   Name,
                   Exchange_Request__c,
                   Exchange_Request__r.Name,
                   Exchange_Request__r.Skill_Offering__r.Skill__r.Name,
                   Exchange_Request__r.Requester__c,
                   Exchange_Request__r.Requester__r.Name,
                   Exchange_Request__r.Provider__c,
                   Exchange_Request__r.Provider__r.Name,
                   Start_Date_Time__c,
                   End_Date_Time__c,
                   Status__c,
                   Session_Duration_Hours__c
            FROM Mentorship_Session__c
            WHERE (
                Exchange_Request__r.Requester__c = :UserInfo.getUserId()
                OR
                Exchange_Request__r.Provider__c = :UserInfo.getUserId()
            )
            WITH USER_MODE
            ORDER BY Start_Date_Time__c DESC
            LIMIT 100
        ];

        return sessions;
    }


    // 6. Get Completed Sessions Eligible for Feedback
    @AuraEnabled(cacheable=true)
    public static List<Mentorship_Session__c> getCompletedSessionsForFeedback() {

        Id currentUserId = UserInfo.getUserId();

        List<Mentorship_Session__c> completedSessions = [
            SELECT Id,
                   Name,
                   Exchange_Request__c,
                   Exchange_Request__r.Name,
                   Exchange_Request__r.Skill_Offering__r.Skill__r.Name,
                   Exchange_Request__r.Requester__c,
                   Exchange_Request__r.Requester__r.Name,
                   Exchange_Request__r.Provider__c,
                   Exchange_Request__r.Provider__r.Name,
                   End_Date_Time__c
            FROM Mentorship_Session__c
            WHERE Status__c = 'Completed'
            AND (
                Exchange_Request__r.Requester__c = :currentUserId
                OR Exchange_Request__r.Provider__c = :currentUserId
            )
            WITH USER_MODE
            ORDER BY End_Date_Time__c DESC
            LIMIT 100
        ];

        Set<Id> sessionIds = new Set<Id>();

        for (Mentorship_Session__c sessionRecord : completedSessions) {
            sessionIds.add(sessionRecord.Id);
        }

        Set<Id> alreadyReviewedSessionIds = new Set<Id>();

        if (!sessionIds.isEmpty()) {

            for (Feedback__c feedbackRecord : [
                SELECT Mentorship_Session__c
                FROM Feedback__c
                WHERE Reviewer__c = :currentUserId
                AND Mentorship_Session__c IN :sessionIds
                WITH USER_MODE
            ]) {
                alreadyReviewedSessionIds.add(
                    feedbackRecord.Mentorship_Session__c
                );
            }
        }

        List<Mentorship_Session__c> eligibleSessions =
            new List<Mentorship_Session__c>();

        for (Mentorship_Session__c sessionRecord : completedSessions) {

            if (!alreadyReviewedSessionIds.contains(sessionRecord.Id)) {
                eligibleSessions.add(sessionRecord);
            }
        }

        return eligibleSessions;
    }
}
