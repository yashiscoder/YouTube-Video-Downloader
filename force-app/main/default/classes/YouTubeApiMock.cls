@IsTest
global class YouTubeApiMock implements HttpCalloutMock {

    global HTTPResponse respond(HTTPRequest request) {

        HttpResponse response = new HttpResponse();

        response.setStatusCode(200);
        response.setHeader('Content-Type', 'application/json');

        response.setBody(
            '{"userId":1,"id":1,"title":"Test Video","body":"Test Body"}'
        );

        return response;
    }
}