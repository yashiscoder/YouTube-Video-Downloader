import { LightningElement } from 'lwc';
import getYouTubeVideoInfo from '@salesforce/apex/YouTubeDownloaderController.getYouTubeVideoInfo';

export default class YtDownload extends LightningElement {

    videoUrl = '';
    videoInfo;
    errorMessage = '';
    isLoading = false;


    handleUrlChange(event) {
        this.videoUrl = event.target.value;
        this.errorMessage = '';
    }


    async handleGetVideo() {

        this.errorMessage = '';
        this.videoInfo = null;


        if (!this.videoUrl.trim()) {
            this.errorMessage = 'Please enter a YouTube URL.';
            return;
        }


        const videoId = this.extractVideoId(this.videoUrl);


        if (!videoId) {
            this.errorMessage = 'Please enter a valid YouTube URL.';
            return;
        }


        this.isLoading = true;


        try {

            this.videoInfo =
                await getYouTubeVideoInfo({
                    videoId: videoId
                });

        } catch (error) {

            console.error('YouTube API Error:', error);

            this.errorMessage =
                this.getErrorMessage(error);

        } finally {

            this.isLoading = false;
        }
    }


    extractVideoId(url) {

        try {

            const parsedUrl = new URL(url);


            // youtube.com/watch?v=VIDEO_ID
            if (
                parsedUrl.hostname.includes('youtube.com') &&
                parsedUrl.searchParams.get('v')
            ) {
                return parsedUrl.searchParams.get('v');
            }


            // youtu.be/VIDEO_ID
            if (
                parsedUrl.hostname === 'youtu.be'
            ) {
                return parsedUrl.pathname.substring(1);
            }


            // youtube.com/shorts/VIDEO_ID
            if (
                parsedUrl.hostname.includes('youtube.com') &&
                parsedUrl.pathname.startsWith('/shorts/')
            ) {
                return parsedUrl.pathname.split('/')[2];
            }


            return null;

        } catch (error) {

            return null;
        }
    }


    getErrorMessage(error) {

        if (error?.body?.message) {
            return error.body.message;
        }

        if (error?.message) {
            return error.message;
        }

        return 'Something went wrong while fetching the video.';
    }


    get hasVideoInfo() {
        return !!this.videoInfo;
    }


    get formattedDuration() {

        if (!this.videoInfo?.duration) {
            return '';
        }

        return this.videoInfo.duration
            .replace('PT', '')
            .replace('H', 'h ')
            .replace('M', 'm ')
            .replace('S', 's');
    }
    selectedFormat = 'mp4';
selectedQuality = '720p';

formatOptions = [
    { label: 'MP4', value: 'mp4' },
    { label: 'MP3', value: 'mp3' }
];

qualityOptions = [
    { label: '360p', value: '360p' },
    { label: '480p', value: '480p' },
    { label: '720p', value: '720p' },
    { label: '1080p', value: '1080p' }
];
handleFormatChange(event) {
    this.selectedFormat = event.detail.value;
}

handleQualityChange(event) {
    this.selectedQuality = event.detail.value;
}
handleDownload() {

    this.errorMessage =
        `Selected ${this.selectedFormat.toUpperCase()} ${this.selectedQuality}.`;
}
}