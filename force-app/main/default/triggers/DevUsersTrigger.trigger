trigger DevUsersTrigger on DevUser__c (after insert, after update) {
    
    DevUsersHandler.devUserTriggerHandler(Trigger.new, Trigger.oldMap);
}