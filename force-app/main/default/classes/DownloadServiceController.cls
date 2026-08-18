public with sharing class DownloadServiceController{
    @AuraEnabled
    public static DownloadResponse getDownloadInfo(
        String videoUrl,
        String format,
        String quality
    ){
        if (String.isBlank(videoUrl)||String.isBlank(format)||String.isBlank(quality)){
            throw new AuraHandledException('Please give valid YouTube Video URL, format, and quality');
        }

        DownloadResponse result = new DownloadResponse();

        result.status = 'READY';
        result.format = format;
        result.quality = quality;

        return result;
    }
    public class DownloadResponse{
        @AuraEnabled
        public String status;
        @AuraEnabled
        public String format;
        @AuraEnabled
        public String quality;
    }
}