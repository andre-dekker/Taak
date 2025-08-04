public with sharing class DevUsersQueueable implements Queueable, Database.AllowsCallouts {
    
    private List<Id> devUserIdsToProcess;
    private Integer currentIndex;
    
    public DevUsersQueueable(List<DevUser__c> devUsers) {
        this.devUserIdsToProcess = new List<Id>();
        for(DevUser__c devUser : devUsers) {
            this.devUserIdsToProcess.add(devUser.Id);
        }
        this.currentIndex = 0;
    }
    
    public void execute(QueueableContext context) {
        Integer batchSize = 200;
        Integer endIndex = Math.min(currentIndex + batchSize, devUserIdsToProcess.size());
        
        List<Id> currentBatchIds = new List<Id>();
        for (Integer i = currentIndex; i < endIndex; i++) {
            currentBatchIds.add(devUserIdsToProcess[i]);
        }
        
        List<DevUser__c> devUsers = [SELECT Id, Login__c, Bio__c, Type__c, ExternalId__c FROM DevUser__c WHERE Id IN :currentBatchIds];
        List<DevUser__c> usersToUpdate = new List<DevUser__c>();
        
        for (DevUser__c devUser : devUsers) {
            try {
                Dev_User_Configs__mdt config = [SELECT BaseURL__c FROM Dev_User_Configs__mdt LIMIT 1];
                String endpoint = config.BaseURL__c + '/' + devUser.Login__c;
                HttpResponse response = DevUsersApi.sendGet(endpoint, null);

                Map<String,Object> deserializedJson = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());

                devUser.Bio__c = (String) deserializedJson.get('bio');
                devUser.Type__c = (String) deserializedJson.get('type');
                devUser.ExternalId__c = (Decimal) deserializedJson.get('id');
                
                usersToUpdate.add(devUser);
            } catch (Exception e) {
                System.debug('Erro ao processar DevUser ' + devUser.Login__c + ': ' + e.getMessage());
            }
        }
        
        if (!usersToUpdate.isEmpty()) {
            Database.update(usersToUpdate, false);
        }
        
        if (endIndex < devUserIdsToProcess.size()) {
            currentIndex = endIndex;
            System.enqueueJob(this);
        }
    }
} 