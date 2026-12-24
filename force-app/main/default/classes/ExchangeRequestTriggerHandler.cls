
public with sharing class ExchangeRequestTriggerHandler {

    public static void handleAfterInsert(
        List<Exchange_Request__c> newRequests
    ) {
        SkillSwapSharingService.shareExchangeRequests(newRequests);
    }

    public static void handleAfterUpdate(
        List<Exchange_Request__c> newRequests,
        Map<Id, Exchange_Request__c> oldMap
    ) {

        // Reconcile Exchange Request participant access
        SkillSwapSharingService.shareExchangeRequests(newRequests);

        // Also reconcile all related Mentorship Session access
        Set<Id> updatedRequestIds = new Set<Id>();
        Set<Id> acceptedRequestIds = new Set<Id>();

        for (Exchange_Request__c request : newRequests) {

            updatedRequestIds.add(request.Id);

            Exchange_Request__c oldRequest = oldMap.get(request.Id);

            if (
                request.Status__c == 'Accepted' &&
                oldRequest.Status__c != 'Accepted'
            ) {
                acceptedRequestIds.add(request.Id);
            }
        }

        SkillSwapSharingService.shareMentorshipSessionsForRequests(
            updatedRequestIds
        );

        if (acceptedRequestIds.isEmpty()) {
            return;
        }

        Set<Id> requestsWithSessions = new Set<Id>();

        for (Mentorship_Session__c session : [
            SELECT Id, Exchange_Request__c
            FROM Mentorship_Session__c
            WHERE Exchange_Request__c IN :acceptedRequestIds
        ]) {
            requestsWithSessions.add(session.Exchange_Request__c);
        }

        List<Mentorship_Session__c> sessionsToCreate =
            new List<Mentorship_Session__c>();

        for (Id requestId : acceptedRequestIds) {

            if (!requestsWithSessions.contains(requestId)) {

                sessionsToCreate.add(new Mentorship_Session__c(
                    Exchange_Request__c = requestId,
                    Status__c = 'Scheduled'
                ));
            }
        }

        if (!sessionsToCreate.isEmpty()) {
            insert sessionsToCreate;
        }
    }
}
