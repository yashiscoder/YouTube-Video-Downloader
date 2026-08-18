public with sharing class DownloadServiceController {

    private static final String CLOUDCONVERT_ENDPOINT =
        'callout:CloudConvert_API/jobs';


    @AuraEnabled
    public static DownloadResponse createDownload(
        String mediaUrl,
        String format,
        String quality
    ) {

        if (String.isBlank(mediaUrl)) {
            throw new AuraHandledException(
                'Media URL is required.'
            );
        }

        if (String.isBlank(format)) {
            throw new AuraHandledException(
                'Format is required.'
            );
        }

        if (String.isBlank(quality)) {
            throw new AuraHandledException(
                'Quality is required.'
            );
        }


        // Create CloudConvert job

        HttpRequest request = new HttpRequest();

        request.setEndpoint(
            CLOUDCONVERT_ENDPOINT
        );

        request.setMethod('POST');

        request.setHeader(
            'Content-Type',
            'application/json'
        );


        // CloudConvert tasks

        Map<String, Object> tasks =
            new Map<String, Object>();


        // Import source file
String inputExtension = 'mp4';

if (mediaUrl.toLowerCase().contains('.mp3')) {
    inputExtension = 'mp3';
} else if (mediaUrl.toLowerCase().contains('.mov')) {
    inputExtension = 'mov';
} else if (mediaUrl.toLowerCase().contains('.webm')) {
    inputExtension = 'webm';
} else if (mediaUrl.toLowerCase().contains('.m4v')) {
    inputExtension = 'm4v';
}

String inputFilename =
    'input.' + inputExtension;

        tasks.put(
    'import-file',
    new Map<String, Object>{
        'operation' => 'import/url',
        'url' => mediaUrl,
        'filename' => 'input.mp4'
    }
);


        // Convert file

        tasks.put(
            'convert-file',
            new Map<String, Object>{
                'operation' => 'convert',
                'input' => 'import-file',
                'output_format' => format
            }
        );


        // Export file

        tasks.put(
            'export-file',
            new Map<String, Object>{
                'operation' => 'export/url',
                'input' => 'convert-file'
            }
        );


        Map<String, Object> payload =
            new Map<String, Object>{
                'tasks' => tasks
            };


        request.setBody(
            JSON.serialize(payload)
        );


        Http http = new Http();

        HttpResponse response =
            http.send(request);


        if (response.getStatusCode() < 200 ||
    response.getStatusCode() >= 300) {

    throw new AuraHandledException(
        'CloudConvert job creation failed. Status: ' +
        response.getStatusCode() +
        '. Response: ' +
        response.getBody()
    );
}


        Map<String, Object> responseData =
            (Map<String, Object>) JSON.deserializeUntyped(
                response.getBody()
            );


        Map<String, Object> job =
            (Map<String, Object>) responseData.get('data');


        String jobId =
            (String) job.get('id');


        DownloadResponse result =
            new DownloadResponse();

        result.status = 'PROCESSING';

        result.jobId = jobId;

        result.format = format;

        result.quality = quality;


        return result;
    }


    @AuraEnabled
public static DownloadResponse checkDownloadStatus(String jobId) {

    if (String.isBlank(jobId)) {
        throw new AuraHandledException(
            'Job ID is required.'
        );
    }

    HttpRequest request = new HttpRequest();

    request.setEndpoint(
        'callout:CloudConvert_API/jobs/' +
        EncodingUtil.urlEncode(jobId, 'UTF-8')
    );

    request.setMethod('GET');

    Http http = new Http();

    HttpResponse response = http.send(request);

    if (response.getStatusCode() != 200) {
        throw new AuraHandledException(
            'Unable to check CloudConvert job. Status: ' +
            response.getStatusCode() +
            '. Response: ' +
            response.getBody()
        );
    }

    Map<String, Object> responseData =
        (Map<String, Object>) JSON.deserializeUntyped(
            response.getBody()
        );

    Map<String, Object> job =
        (Map<String, Object>) responseData.get('data');

    String status =
        (String) job.get('status');
    System.debug(
        'CLOUDCONVERT JOB RESPONSE: ' +
        JSON.serializePretty(job)
    );
    System.debug(
        'CLOUDCONVERT STATUS: ' +
        status
    );

    DownloadResponse result =
        new DownloadResponse();

    result.status = status;
    result.jobId = jobId;


    // =====================================================
    // Job failed
    // =====================================================

    if (status == 'error') {

    result.errorMessage =
        'CloudConvert job failed: ' +
        JSON.serialize(job);

    return result;
}


    // =====================================================
    // Job finished
    // =====================================================

    if (status == 'finished') {

        List<Object> tasks =
            (List<Object>) job.get('tasks');

        if (tasks != null) {

            for (Object taskObject : tasks) {

                Map<String, Object> task =
                    (Map<String, Object>) taskObject;

                String taskName =
                    (String) task.get('name');


                if (taskName == 'export-file') {

                    Map<String, Object> taskResult =
                        (Map<String, Object>)
                        task.get('result');


                    if (taskResult != null) {

                        List<Object> files =
                            (List<Object>)
                            taskResult.get('files');


                        if (
                            files != null &&
                            !files.isEmpty()
                        ) {

                            Map<String, Object> file =
                                (Map<String, Object>)
                                files[0];

                            result.downloadUrl =
                                (String)
                                file.get('url');
                        }
                    }
                }
            }
        }
    }

    return result;
}


    public class DownloadResponse {

        @AuraEnabled
        public String errorMessage;

        @AuraEnabled
        public String status;

        @AuraEnabled
        public String jobId;

        @AuraEnabled
        public String format;

        @AuraEnabled
        public String quality;

        @AuraEnabled
        public String downloadUrl;
    }
}