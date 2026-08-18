String jobId = '6a7c6905-9828-4bf3-b05b-84328a08dfd9';

Http http = new Http();

HttpRequest request = new HttpRequest();

request.setEndpoint(
    'callout:CloudConvert_API/jobs/' +
    jobId
);

request.setMethod('GET');

HttpResponse response =
    http.send(request);

System.debug(
    'STATUS: ' +
    response.getStatusCode()
);

System.debug(
    'BODY: ' +
    response.getBody()
);