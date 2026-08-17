public with sharing class YouTubeDownloaderController {

    // =========================================================
    // 1. Simple method - used to verify LWC -> Apex communication
    // =========================================================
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


    // =========================================================
    // 2. Get YouTube video information from YouTube Data API
    // =========================================================
    @AuraEnabled
    public static YouTubeVideoResponse getYouTubeVideoInfo(
        String videoId
    ) {

        // Validate Video ID
        if (String.isBlank(videoId)) {

            AuraHandledException ex =
                new AuraHandledException(
                    'YouTube Video ID is required.'
                );

            ex.setMessage(
                'YouTube Video ID is required.'
            );

            throw ex;
        }


        // Create HTTP client
        Http http = new Http();

        // Create request
        HttpRequest request = new HttpRequest();


        // YouTube API endpoint
        String endpoint =
            'callout:YouTube_API/youtube/v3/videos' +
            '?part=snippet,contentDetails,statistics' +
            '&id=' +
            EncodingUtil.urlEncode(
                videoId,
                'UTF-8'
            );


        // Configure request
        request.setEndpoint(endpoint);
        request.setMethod('GET');


        // Send request
        HttpResponse response = http.send(request);


        // Check HTTP status
        if (response.getStatusCode() != 200) {

            throw new AuraHandledException(
                'YouTube API request failed. Status: ' +
                response.getStatusCode()
            );
        }


        // Convert JSON response into Apex object
        YouTubeApiResponse apiResponse =
            (YouTubeApiResponse) JSON.deserialize(
                response.getBody(),
                YouTubeApiResponse.class
            );


        // Check whether video exists
        if (
            apiResponse.items == null ||
            apiResponse.items.isEmpty()
        ) {

            throw new AuraHandledException(
                'No YouTube video found for this Video ID.'
            );
        }


        // Get first video
        YouTubeVideo video =
            apiResponse.items[0];


        // Create clean response for LWC
        YouTubeVideoResponse result =
            new YouTubeVideoResponse();


        result.videoId =
            video.id;

        result.title =
            video.snippet.title;

        result.description =
            video.snippet.description;

        result.channelTitle =
            video.snippet.channelTitle;

        result.thumbnailUrl =
            video.snippet.thumbnails.high.url;

        result.duration =
            video.contentDetails.duration;

        result.viewCount =
            video.statistics.viewCount;


        return result;
    }


    // =========================================================
    // 3. Root YouTube API response
    // =========================================================
    public class YouTubeApiResponse {

        public List<YouTubeVideo> items;
    }


    // =========================================================
    // 4. YouTube Video
    // =========================================================
    public class YouTubeVideo {

        public String id;

        public YouTubeSnippet snippet;

        public YouTubeContentDetails contentDetails;

        public YouTubeStatistics statistics;
    }


    // =========================================================
    // 5. YouTube Snippet
    // =========================================================
    public class YouTubeSnippet {

        public String title;

        public String description;

        public String channelTitle;

        public YouTubeThumbnails thumbnails;
    }


    // =========================================================
    // 6. YouTube Thumbnails
    // =========================================================
    public class YouTubeThumbnails {

        public YouTubeThumbnail high;
    }


    // =========================================================
    // 7. YouTube Thumbnail
    // =========================================================
    public class YouTubeThumbnail {

        public String url;
    }


    // =========================================================
    // 8. YouTube Content Details
    // =========================================================
    public class YouTubeContentDetails {

        public String duration;
    }


    // =========================================================
    // 9. YouTube Statistics
    // =========================================================
    public class YouTubeStatistics {

        public String viewCount;
    }


    // =========================================================
    // 10. Clean response sent to LWC
    // =========================================================
    public class YouTubeVideoResponse {

        @AuraEnabled
        public String videoId;

        @AuraEnabled
        public String title;

        @AuraEnabled
        public String description;

        @AuraEnabled
        public String channelTitle;

        @AuraEnabled
        public String thumbnailUrl;

        @AuraEnabled
        public String duration;

        @AuraEnabled
        public String viewCount;
    }
}