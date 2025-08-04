public with sharing class DevUsersService {
    public static void processManyDevUsers(List<DevUser__c> devUsers) {
        if (devUsers != null && !devUsers.isEmpty()) {
            System.enqueueJob(new DevUsersQueueable(devUsers));
        }
    }
}