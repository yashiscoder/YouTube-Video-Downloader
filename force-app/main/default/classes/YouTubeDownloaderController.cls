public with sharing class YouTubeDownloaderController {

    @AuraEnabled
    public static String getVideoInfo(String videoId) {

        if (String.isBlank(videoId)) {
            AuraHandledException ex =
                new AuraHandledException('Video ID is required.');

            ex.setMessage('Video ID is required.');

            throw ex;
        }

        return 'Apex received Video ID: ' + videoId;
    }
}