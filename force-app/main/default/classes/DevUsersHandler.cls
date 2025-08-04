public with sharing class DevUsersHandler {
    public static void devUserTriggerHandler(List<DevUser__c> newDevUser, Map<Id, DevUser__c> oldUsers){

        List<DevUser__c> usersToProcess = new List<DevUser__c>();
        
        for(DevUser__c devUser : newDevUser){
            if(oldUsers != null && oldUsers.containsKey(devUser.Id)){
                DevUser__c oldDevUser = oldUsers.get(devUser.Id);
                if(devUser.Login__c != oldDevUser.Login__c){
                    usersToProcess.add(devUser);
                }
            }else{
                usersToProcess.add(devUser);
            }
        }
        
        if (!usersToProcess.isEmpty()) {
            DevUsersService.processManyDevUsers(usersToProcess);
        }
    }
}