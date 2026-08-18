import { LightningElement } from 'lwc';

import getYouTubeVideoInfo
    from '@salesforce/apex/YouTubeDownloaderController.getYouTubeVideoInfo';

import getDownloadInfo
    from '@salesforce/apex/DownloadServiceController.getDownloadInfo';


export default class YtDownload extends LightningElement {

    // =========================================================
    // Video information
    // =========================================================

    videoUrl = '';

    videoInfo = null;


    // =========================================================
    // Download options
    // =========================================================

    selectedFormat = 'mp4';

    selectedQuality = '720p';


    formatOptions = [
        {
            label: 'MP4',
            value: 'mp4'
        },
        {
            label: 'MP3',
            value: 'mp3'
        }
    ];


    qualityOptions = [
        {
            label: '360p',
            value: '360p'
        },
        {
            label: '480p',
            value: '480p'
        },
        {
            label: '720p',
            value: '720p'
        },
        {
            label: '1080p',
            value: '1080p'
        }
    ];


    // =========================================================
    // UI state
    // =========================================================

    errorMessage = '';

    successMessage = '';

    isLoading = false;

    isDownloading = false;


    // =========================================================
    // URL input
    // =========================================================

    handleUrlChange(event) {

        this.videoUrl = event.target.value;

        this.errorMessage = '';

        this.successMessage = '';

        this.videoInfo = null;
    }


    // =========================================================
    // Get video information
    // =========================================================

    async handleGetVideo() {

        this.errorMessage = '';

        this.successMessage = '';

        this.videoInfo = null;


        if (!this.videoUrl.trim()) {

            this.errorMessage =
                'Please enter a YouTube URL.';

            return;
        }


        const videoId =
            this.extractVideoId(this.videoUrl);


        if (!videoId) {

            this.errorMessage =
                'Please enter a valid YouTube URL.';

            return;
        }


        this.isLoading = true;


        try {

            this.videoInfo =
                await getYouTubeVideoInfo({
                    videoId: videoId
                });

        } catch (error) {

            console.error(
                'YouTube API Error:',
                error
            );

            this.errorMessage =
                this.getErrorMessage(error);

        } finally {

            this.isLoading = false;
        }
    }


    // =========================================================
    // Extract YouTube Video ID
    // =========================================================

    extractVideoId(url) {

        try {

            const parsedUrl =
                new URL(url);


            // -----------------------------------------------
            // youtube.com/watch?v=VIDEO_ID
            // -----------------------------------------------

            if (
                parsedUrl.hostname.includes('youtube.com') &&
                parsedUrl.searchParams.get('v')
            ) {

                return parsedUrl.searchParams.get('v');
            }


            // -----------------------------------------------
            // youtu.be/VIDEO_ID
            // -----------------------------------------------

            if (
                parsedUrl.hostname === 'youtu.be'
            ) {

                return parsedUrl.pathname
                    .substring(1);
            }


            // -----------------------------------------------
            // youtube.com/shorts/VIDEO_ID
            // -----------------------------------------------

            if (
                parsedUrl.hostname.includes('youtube.com') &&
                parsedUrl.pathname.startsWith('/shorts/')
            ) {

                return parsedUrl.pathname
                    .split('/')[2];
            }


            return null;

        } catch (error) {

            return null;
        }
    }


    // =========================================================
    // Format change
    // =========================================================

    handleFormatChange(event) {

        this.selectedFormat =
            event.detail.value;

        this.successMessage = '';

        this.errorMessage = '';
    }


    // =========================================================
    // Quality change
    // =========================================================

    handleQualityChange(event) {

        this.selectedQuality =
            event.detail.value;

        this.successMessage = '';

        this.errorMessage = '';
    }


    // =========================================================
    // Download
    // =========================================================

    async handleDownload() {

        this.errorMessage = '';

        this.successMessage = '';


        if (!this.videoUrl.trim()) {

            this.errorMessage =
                'Please enter a YouTube URL first.';

            return;
        }


        if (!this.videoInfo) {

            this.errorMessage =
                'Please click "Get Video Info" first.';

            return;
        }


        this.isDownloading = true;


        try {

            const result =
                await getDownloadInfo({

                    videoUrl: this.videoUrl,

                    format: this.selectedFormat,

                    quality: this.selectedQuality
                });


            if (result.status === 'READY') {

                this.successMessage =
                    `Download request ready: ${this.selectedFormat.toUpperCase()} ${this.selectedQuality}.`;
            }


        } catch (error) {

            console.error(
                'Download API Error:',
                error
            );

            this.errorMessage =
                this.getErrorMessage(error);

        } finally {

            this.isDownloading = false;
        }
    }


    // =========================================================
    // Error handler
    // =========================================================

    getErrorMessage(error) {

        if (error?.body?.message) {

            return error.body.message;
        }


        if (error?.message) {

            return error.message;
        }


        return 'Something went wrong.';
    }


    // =========================================================
    // Getters
    // =========================================================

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
}