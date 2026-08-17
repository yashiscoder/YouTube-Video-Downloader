@IsTest
private class YouTubeDownloaderControllerTest {

    @IsTest
    static void testGetVideoInfo() {

        String testVideoId = 'abc123XYZ';

        Test.startTest();

        String result =
            YouTubeDownloaderController.getVideoInfo(testVideoId);

        Test.stopTest();

        System.assertEquals(
            'Apex received Video ID: abc123XYZ',
            result
        );
    }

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
}