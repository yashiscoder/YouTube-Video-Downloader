import { LightningElement } from 'lwc';

import createDownload
    from '@salesforce/apex/DownloadServiceController.createDownload';

import checkDownloadStatus
    from '@salesforce/apex/DownloadServiceController.checkDownloadStatus';

import getYouTubeVideoInfo
    from '@salesforce/apex/YouTubeDownloaderController.getYouTubeVideoInfo';


export default class YtDownload extends LightningElement {

    // =========================================================
    // Video information
    // =========================================================

    videoUrl = '';

    mediaUrl = '';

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
    // YouTube URL input
    // =========================================================

    handleUrlChange(event) {

        this.videoUrl = event.target.value;

        this.errorMessage = '';

        this.successMessage = '';

        this.videoInfo = null;
    }


    // =========================================================
    // Authorized Media URL input
    // =========================================================

    handleMediaUrlChange(event) {

        this.mediaUrl = event.target.value;

        this.errorMessage = '';

        this.successMessage = '';
    }


    // =========================================================
    // Get YouTube video information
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


            const hostname =
                parsedUrl.hostname.toLowerCase();


            // -------------------------------------------------
            // youtube.com/watch?v=VIDEO_ID
            // -------------------------------------------------

            if (
                hostname === 'youtube.com' ||
                hostname === 'www.youtube.com'
            ) {

                const videoId =
                    parsedUrl.searchParams.get('v');

                if (videoId) {

                    return videoId;
                }
            }


            // -------------------------------------------------
            // youtu.be/VIDEO_ID
            // -------------------------------------------------

            if (
                hostname === 'youtu.be'
            ) {

                const videoId =
                    parsedUrl.pathname
                        .split('/')
                        .filter(Boolean)[0];

                if (videoId) {

                    return videoId;
                }
            }


            // -------------------------------------------------
            // youtube.com/shorts/VIDEO_ID
            // -------------------------------------------------

            if (
                (
                    hostname === 'youtube.com' ||
                    hostname === 'www.youtube.com'
                ) &&
                parsedUrl.pathname.startsWith('/shorts/')
            ) {

                const videoId =
                    parsedUrl.pathname
                        .split('/')
                        .filter(Boolean)[1];

                if (videoId) {

                    return videoId;
                }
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
    // Start Download
    // =========================================================

    async handleDownload() {

        this.errorMessage = '';

        this.successMessage = '';


        // -----------------------------------------------------
        // Check video information
        // -----------------------------------------------------

        if (!this.videoInfo) {

            this.errorMessage =
                'Please get the YouTube video information first.';

            return;
        }


        // -----------------------------------------------------
        // Check media URL
        // -----------------------------------------------------

        if (!this.mediaUrl.trim()) {

            this.errorMessage =
                'Please enter an authorized media URL.';

            return;
        }


        // -----------------------------------------------------
        // Validate media URL
        // -----------------------------------------------------

        try {

            const parsedMediaUrl =
                new URL(this.mediaUrl);

            if (
                parsedMediaUrl.protocol !== 'http:' &&
                parsedMediaUrl.protocol !== 'https:'
            ) {

                throw new Error(
                    'Invalid protocol'
                );
            }

        } catch (error) {

            this.errorMessage =
                'Please enter a valid media URL.';

            return;
        }


        this.isDownloading = true;


        try {

            // -------------------------------------------------
            // Create CloudConvert job
            // -------------------------------------------------

            const result =
                await createDownload({

                    mediaUrl: this.mediaUrl,

                    format: this.selectedFormat,

                    quality: this.selectedQuality

                });


            if (
                !result ||
                result.status !== 'PROCESSING' ||
                !result.jobId
            ) {

                throw new Error(
                    'Unable to start the download process.'
                );
            }


            this.successMessage =
                'Download is being prepared...';


            // -------------------------------------------------
            // Wait for CloudConvert job
            // -------------------------------------------------

            const completed =
                await this.waitForDownload(
                    result.jobId
                );


            // -------------------------------------------------
            // Download ready
            // -------------------------------------------------

            if (
    completed.status === 'finished' &&
    completed.downloadUrl
) {

    this.successMessage =
        'Your download is ready!';

    window.open(
        completed.downloadUrl,
        '_blank'
    );

} else {

    throw new Error(
        completed.errorMessage ||
        'Media processing failed.'
    );
}


        } catch (error) {

            console.error(
                'Download Error:',
                error
            );

            this.errorMessage =
                this.getErrorMessage(error);

        } finally {

            this.isDownloading = false;
        }
    }


    // =========================================================
    // Poll CloudConvert Job
    // =========================================================

    async waitForDownload(jobId) {

        const maxAttempts = 20;

        const delay = 3000;


        for (
            let attempt = 0;
            attempt < maxAttempts;
            attempt++
        ) {

            await new Promise(
                resolve =>
                    setTimeout(
                        resolve,
                        delay
                    )
            );


            const result =
                await checkDownloadStatus({
                    jobId: jobId
                });


            console.log(
                'CloudConvert status:',
                result.status
            );


            if (
                result.status === 'finished' ||
                result.status === 'error'
            ) {

                return result;
            }
        }


        throw new Error(
            'Download is taking too long. Please try again.'
        );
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