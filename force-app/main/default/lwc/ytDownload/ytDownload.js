import { LightningElement } from 'lwc';
import getVideoInfo from '@salesforce/apex/YouTubeDownloaderController.getVideoInfo';

export default class YtDownload extends LightningElement {

    youtubeUrl = '';
    videoId = '';
    errorMessage = '';

    handleUrlChange(event) {
        this.youtubeUrl = event.target.value;
        this.errorMessage = '';
        this.videoId = '';
    }

    handleFetch() {
        this.errorMessage = '';
        this.videoId = '';

        if (!this.youtubeUrl) {
            this.errorMessage = 'Please enter a YouTube URL.';
            return;
        }

        const videoId = this.extractVideoId(this.youtubeUrl);

        if (!videoId) {
            this.errorMessage = 'Please enter a valid YouTube URL.';
            return;
        }

        this.videoId = videoId;

        getVideoInfo({ videoId: this.videoId })
            .then(result => {
                console.log('Apex Response:', result);
            })
            .catch(error => {
                console.error('Apex Error:', error);
            });
    }

    extractVideoId(url) {
        try {
            const parsedUrl = new URL(url);

            if (
                parsedUrl.hostname === 'www.youtube.com' ||
                parsedUrl.hostname === 'youtube.com'
            ) {
                if (parsedUrl.pathname === '/watch') {
                    return parsedUrl.searchParams.get('v');
                }

                if (parsedUrl.pathname.startsWith('/shorts/')) {
                    return parsedUrl.pathname.split('/shorts/')[1];
                }
            }

            if (parsedUrl.hostname === 'youtu.be') {
                return parsedUrl.pathname.substring(1);
            }

            return null;

        } catch (error) {
            return null;
        }
    }
}