
public without sharing class SkillSwapSharingService {

    private static String getShareKey(Id recordId, Id userId) {
        return String.valueOf(recordId) + '-' + String.valueOf(userId);
    }

    // 1. Synchronize Exchange Request sharing
    public static void shareExchangeRequests(
        List<Exchange_Request__c> requests
    ) {
        Set<Id> requestIds = new Set<Id>();

        for (Exchange_Request__c request : requests) {
            if (request.Id != null) {
                requestIds.add(request.Id);
            }
        }

        if (!requestIds.isEmpty()) {
            syncExchangeRequests(requestIds);
        }
    }

    public static void syncExchangeRequests(Set<Id> requestIds) {

        if (requestIds == null || requestIds.isEmpty()) {
            return;
        }

        Map<Id, Exchange_Request__c> requestMap =
            new Map<Id, Exchange_Request__c>([
                SELECT Id, OwnerId, Requester__c, Provider__c
                FROM Exchange_Request__c
                WHERE Id IN :requestIds
            ]);

        Map<String, Exchange_Request__Share> existingShares =
            new Map<String, Exchange_Request__Share>();

        for (Exchange_Request__Share shareRecord : [
            SELECT Id, ParentId, UserOrGroupId
            FROM Exchange_Request__Share
            WHERE ParentId IN :requestIds
            AND RowCause = 'Manual'
        ]) {
            existingShares.put(
                getShareKey(shareRecord.ParentId, shareRecord.UserOrGroupId),
                shareRecord
            );
        }

        Set<String> desiredKeys = new Set<String>();
        List<Exchange_Request__Share> sharesToInsert =
            new List<Exchange_Request__Share>();

        for (Exchange_Request__c request : requestMap.values()) {

            Set<Id> participantIds = new Set<Id>{
                request.Requester__c,
                request.Provider__c
            };

            for (Id participantId : participantIds) {

                if (participantId == null ||
                    participantId == request.OwnerId) {
                    continue;
                }

                String key = getShareKey(request.Id, participantId);
                desiredKeys.add(key);

                if (!existingShares.containsKey(key)) {
                    sharesToInsert.add(new Exchange_Request__Share(
                        ParentId = request.Id,
                        UserOrGroupId = participantId,
                        AccessLevel = 'Read',
                        RowCause = Schema.Exchange_Request__Share.RowCause.Manual
                    ));
                }
            }
        }

        List<Exchange_Request__Share> sharesToDelete =
            new List<Exchange_Request__Share>();

        for (String key : existingShares.keySet()) {
            if (!desiredKeys.contains(key)) {
                sharesToDelete.add(existingShares.get(key));
            }
        }

        if (!sharesToDelete.isEmpty()) {
            delete sharesToDelete;
        }

        if (!sharesToInsert.isEmpty()) {
            insert sharesToInsert;
        }
    }


    // 2. Synchronize Mentorship Session sharing
    public static void shareMentorshipSessions(
        List<Mentorship_Session__c> sessions
    ) {
        Set<Id> sessionIds = new Set<Id>();

        for (Mentorship_Session__c sessionRecord : sessions) {
            if (sessionRecord.Id != null) {
                sessionIds.add(sessionRecord.Id);
            }
        }

        if (!sessionIds.isEmpty()) {
            syncMentorshipSessions(sessionIds);
        }
    }

    public static void shareMentorshipSessionsForRequests(
        Set<Id> requestIds
    ) {
        if (requestIds == null || requestIds.isEmpty()) {
            return;
        }

        Set<Id> sessionIds = new Set<Id>();

        for (Mentorship_Session__c sessionRecord : [
            SELECT Id
            FROM Mentorship_Session__c
            WHERE Exchange_Request__c IN :requestIds
        ]) {
            sessionIds.add(sessionRecord.Id);
        }

        if (!sessionIds.isEmpty()) {
            syncMentorshipSessions(sessionIds);
        }
    }

    private static void syncMentorshipSessions(Set<Id> sessionIds) {

        Map<Id, Mentorship_Session__c> sessionMap =
            new Map<Id, Mentorship_Session__c>([
                SELECT Id, OwnerId,
                       Exchange_Request__r.Requester__c,
                       Exchange_Request__r.Provider__c
                FROM Mentorship_Session__c
                WHERE Id IN :sessionIds
            ]);

        Map<String, Mentorship_Session__Share> existingShares =
            new Map<String, Mentorship_Session__Share>();

        for (Mentorship_Session__Share shareRecord : [
            SELECT Id, ParentId, UserOrGroupId
            FROM Mentorship_Session__Share
            WHERE ParentId IN :sessionIds
            AND RowCause = 'Manual'
        ]) {
            existingShares.put(
                getShareKey(shareRecord.ParentId, shareRecord.UserOrGroupId),
                shareRecord
            );
        }

        Set<String> desiredKeys = new Set<String>();
        List<Mentorship_Session__Share> sharesToInsert =
            new List<Mentorship_Session__Share>();

        for (Mentorship_Session__c sessionRecord : sessionMap.values()) {

            Set<Id> participantIds = new Set<Id>();

            if (sessionRecord.Exchange_Request__r != null) {
                participantIds.add(
                    sessionRecord.Exchange_Request__r.Requester__c
                );
                participantIds.add(
                    sessionRecord.Exchange_Request__r.Provider__c
                );
            }

            for (Id participantId : participantIds) {

                if (participantId == null ||
                    participantId == sessionRecord.OwnerId) {
                    continue;
                }

                String key = getShareKey(sessionRecord.Id, participantId);
                desiredKeys.add(key);

                if (!existingShares.containsKey(key)) {
                    sharesToInsert.add(new Mentorship_Session__Share(
                        ParentId = sessionRecord.Id,
                        UserOrGroupId = participantId,
                        AccessLevel = 'Read',
                        RowCause = Schema.Mentorship_Session__Share.RowCause.Manual
                    ));
                }
            }
        }

        List<Mentorship_Session__Share> sharesToDelete =
            new List<Mentorship_Session__Share>();

        for (String key : existingShares.keySet()) {
            if (!desiredKeys.contains(key)) {
                sharesToDelete.add(existingShares.get(key));
            }
        }

        if (!sharesToDelete.isEmpty()) {
            delete sharesToDelete;
        }

        if (!sharesToInsert.isEmpty()) {
            insert sharesToInsert;
        }
    }


    // 3. Synchronize Feedback sharing
    public static void shareFeedback(
        List<Feedback__c> feedbackRecords
    ) {
        Set<Id> feedbackIds = new Set<Id>();

        for (Feedback__c feedbackRecord : feedbackRecords) {
            if (feedbackRecord.Id != null) {
                feedbackIds.add(feedbackRecord.Id);
            }
        }

        if (feedbackIds.isEmpty()) {
            return;
        }

        Map<Id, Feedback__c> feedbackMap =
            new Map<Id, Feedback__c>([
                SELECT Id, OwnerId, Reviewer__c, Reviewee__c
                FROM Feedback__c
                WHERE Id IN :feedbackIds
            ]);

        Map<String, Feedback__Share> existingShares =
            new Map<String, Feedback__Share>();

        for (Feedback__Share shareRecord : [
            SELECT Id, ParentId, UserOrGroupId
            FROM Feedback__Share
            WHERE ParentId IN :feedbackIds
            AND RowCause = 'Manual'
        ]) {
            existingShares.put(
                getShareKey(shareRecord.ParentId, shareRecord.UserOrGroupId),
                shareRecord
            );
        }

        Set<String> desiredKeys = new Set<String>();
        List<Feedback__Share> sharesToInsert =
            new List<Feedback__Share>();

        for (Feedback__c feedbackRecord : feedbackMap.values()) {

            Set<Id> participantIds = new Set<Id>{
                feedbackRecord.Reviewer__c,
                feedbackRecord.Reviewee__c
            };

            for (Id participantId : participantIds) {

                if (participantId == null ||
                    participantId == feedbackRecord.OwnerId) {
                    continue;
                }

                String key = getShareKey(feedbackRecord.Id, participantId);
                desiredKeys.add(key);

                if (!existingShares.containsKey(key)) {
                    sharesToInsert.add(new Feedback__Share(
                        ParentId = feedbackRecord.Id,
                        UserOrGroupId = participantId,
                        AccessLevel = 'Read',
                        RowCause = Schema.Feedback__Share.RowCause.Manual
                    ));
                }
            }
        }

        List<Feedback__Share> sharesToDelete =
            new List<Feedback__Share>();

        for (String key : existingShares.keySet()) {
            if (!desiredKeys.contains(key)) {
                sharesToDelete.add(existingShares.get(key));
            }
        }

        if (!sharesToDelete.isEmpty()) {
            delete sharesToDelete;
        }

        if (!sharesToInsert.isEmpty()) {
            insert sharesToInsert;
        }
    }
}
