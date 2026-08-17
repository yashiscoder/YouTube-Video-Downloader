YouTubeDownloaderController.YouTubeVideoResponse response =
    YouTubeDownloaderController.getYouTubeVideoInfo('dQw4w9WgXcQ');

System.debug('================================');
System.debug('Video ID: ' + response.videoId);
System.debug('Title: ' + response.title);
System.debug('Channel: ' + response.channelTitle);
System.debug('Thumbnail: ' + response.thumbnailUrl);
System.debug('Duration: ' + response.duration);
System.debug('Views: ' + response.viewCount);
System.debug('================================');