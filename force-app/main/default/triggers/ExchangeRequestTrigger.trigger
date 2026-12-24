
trigger ExchangeRequestTrigger on Exchange_Request__c (
    after insert,
    after update
) {

    if (Trigger.isAfter && Trigger.isInsert) {

        ExchangeRequestTriggerHandler.handleAfterInsert(
            Trigger.new
        );

    }

    if (Trigger.isAfter && Trigger.isUpdate) {

        ExchangeRequestTriggerHandler.handleAfterUpdate(
            Trigger.new,
            Trigger.oldMap
        );

    }
}
