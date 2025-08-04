public class HttpUtils {
    public static HttpResponse sendRequest(String endpoint, String body, String method){
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        if(body != null){
            req.setBody(body);
        }
        req.setMethod(method);
        req.setTimeout(120000);
        Http http = new Http();
        return http.send(req);
    }
}