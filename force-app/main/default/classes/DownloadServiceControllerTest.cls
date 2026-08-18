@IsTest
private class DownloadServiceControllerTest {

    @IsTest
    static void testGetDownloadInfo() {

        Test.startTest();

        DownloadServiceController.DownloadResponse result =
            DownloadServiceController.getDownloadInfo(
                'https://www.youtube.com/watch?v=TEST123',
                'mp4',
                '720p'
            );

        Test.stopTest();

        System.assertEquals(
            'READY',
            result.status
        );

        System.assertEquals(
            'mp4',
            result.format
        );

        System.assertEquals(
            '720p',
            result.quality
        );
    }


    @IsTest
    static void testEmptyUrl() {

        Boolean exceptionThrown = false;

        Test.startTest();

        try {

            DownloadServiceController.getDownloadInfo(
                '',
                'mp4',
                '720p'
            );

        } catch (AuraHandledException e) {

            exceptionThrown = true;
        }

        Test.stopTest();

        System.assertEquals(
            true,
            exceptionThrown,
            'Expected an exception for an empty YouTube URL.'
        );
    }


    @IsTest
    static void testEmptyFormat() {

        Boolean exceptionThrown = false;

        Test.startTest();

        try {

            DownloadServiceController.getDownloadInfo(
                'https://www.youtube.com/watch?v=TEST123',
                '',
                '720p'
            );

        } catch (AuraHandledException e) {

            exceptionThrown = true;
        }

        Test.stopTest();

        System.assertEquals(
            true,
            exceptionThrown,
            'Expected an exception for an empty format.'
        );
    }


    @IsTest
    static void testEmptyQuality() {

        Boolean exceptionThrown = false;

        Test.startTest();

        try {

            DownloadServiceController.getDownloadInfo(
                'https://www.youtube.com/watch?v=TEST123',
                'mp4',
                ''
            );

        } catch (AuraHandledException e) {

            exceptionThrown = true;
        }

        Test.stopTest();

        System.assertEquals(
            true,
            exceptionThrown,
            'Expected an exception for an empty quality.'
        );
    }
}