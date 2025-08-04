public with sharing class DevUsersApi {
    public static HttpResponse sendGet(String endpoint, String body){
        return HttpUtils.sendRequest(endpoint, body, 'GET');
    }
}