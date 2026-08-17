YouTubeDownloaderController.VideoApiResponse response =
    YouTubeDownloaderController.testApiCallout();

System.debug('User ID: ' + response.userId);
System.debug('Post ID: ' + response.id);
System.debug('Title: ' + response.title);
System.debug('Body: ' + response.body);