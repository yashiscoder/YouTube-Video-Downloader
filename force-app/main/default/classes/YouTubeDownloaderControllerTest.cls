@IsTest
private class YouTubeDownloaderControllerTest {

    // Mock YouTube API response
    private class YouTubeApiMock implements HttpCalloutMock {

        public HttpResponse respond(HttpRequest request) {

            HttpResponse response = new HttpResponse();

            response.setStatusCode(200);
            response.setHeader(
                'Content-Type',
                'application/json'
            );

            response.setBody(
                '{' +
                    '"kind":"youtube#videoListResponse",' +
                    '"items":[' +
                        '{' +
                            '"id":"TEST_VIDEO_ID",' +
                            '"snippet":{' +
                                '"title":"Test YouTube Video",' +
                                '"description":"This is a test video",' +
                                '"channelTitle":"Test Channel",' +
                                '"thumbnails":{' +
                                    '"high":{' +
                                        '"url":"https://example.com/test-thumbnail.jpg"' +
                                    '}' +
                                '}' +
                            '},' +
                            '"contentDetails":{' +
                                '"duration":"PT5M30S"' +
                            '},' +
                            '"statistics":{' +
                                '"viewCount":"12345"' +
                            '}' +
                        '}' +
                    ']' +
                '}'
            );

            return response;
        }
    }


    // Test 1: getVideoInfo()
    @IsTest
    static void testGetVideoInfo() {

        Test.startTest();

        String result =
            YouTubeDownloaderController.getVideoInfo(
                'abc123XYZ'
            );

        Test.stopTest();

        System.assertEquals(
            'Apex received Video ID: abc123XYZ',
            result
        );
    }


    // Test 2: Empty Video ID
    @IsTest
    static void testEmptyVideoId() {

        Test.startTest();

        try {

            YouTubeDownloaderController.getVideoInfo('');

            System.assert(
                false,
                'Expected an exception.'
            );

        } catch (AuraHandledException e) {

            System.assertEquals(
                'Video ID is required.',
                e.getMessage()
            );
        }

        Test.stopTest();
    }


    // Test 3: YouTube API
    @IsTest
    static void testGetYouTubeVideoInfo() {

        Test.setMock(
            HttpCalloutMock.class,
            new YouTubeApiMock()
        );

        Test.startTest();

        YouTubeDownloaderController.YouTubeVideoResponse result =
            YouTubeDownloaderController.getYouTubeVideoInfo(
                'TEST_VIDEO_ID'
            );

        Test.stopTest();

        System.assertEquals(
            'TEST_VIDEO_ID',
            result.videoId
        );

        System.assertEquals(
            'Test YouTube Video',
            result.title
        );

        System.assertEquals(
            'This is a test video',
            result.description
        );

        System.assertEquals(
            'Test Channel',
            result.channelTitle
        );

        System.assertEquals(
            'https://example.com/test-thumbnail.jpg',
            result.thumbnailUrl
        );

        System.assertEquals(
            'PT5M30S',
            result.duration
        );

        System.assertEquals(
            '12345',
            result.viewCount
        );
    }


    // Test 4: Empty YouTube Video ID
    @IsTest
    static void testEmptyYouTubeVideoId() {

        Test.startTest();

        try {

            YouTubeDownloaderController.getYouTubeVideoInfo('');

            System.assert(
                false,
                'Expected an exception.'
            );

        } catch (AuraHandledException e) {

            System.assertEquals(
                'YouTube Video ID is required.',
                e.getMessage()
            );
        }

        Test.stopTest();
    }
}