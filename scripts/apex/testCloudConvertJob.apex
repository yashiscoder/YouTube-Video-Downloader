Http http = new Http();

HttpRequest request = new HttpRequest();

request.setEndpoint(
    'callout:CloudConvert_API/jobs'
);

request.setMethod('POST');

request.setHeader(
    'Content-Type',
    'application/json'
);

Map<String, Object> tasks =
    new Map<String, Object>();


// 1. Import the source media
tasks.put(
    'import-file',
    new Map<String, Object>{
        'operation' => 'import/url',
        'url' =>
            'https://download.blender.org/peach/bigbuckbunny_movies/BigBuckBunny_320x180.mp4',
        'filename' => 'input.mp4'
    }
);


// 2. Convert it
tasks.put(
    'convert-file',
    new Map<String, Object>{
        'operation' => 'convert',
        'input' => 'import-file',
        'output_format' => 'mp4'
    }
);


// 3. Create temporary download URL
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


HttpResponse response =
    http.send(request);


System.debug(
    'STATUS: ' +
    response.getStatusCode()
);

System.debug(
    'BODY: ' +
    response.getBody()
);