# YouTube Video Downloader — Salesforce LWC + Apex + YouTube Data API + CloudConvert

A Salesforce project that demonstrates how to build a modern media-processing application using **Lightning Web Components (LWC)**, **Apex**, the **YouTube Data API**, Salesforce **Named Credentials / External Credentials**, and the **CloudConvert API**.

> **Important:** The current implementation retrieves YouTube video metadata from a YouTube URL and separately processes an **authorized direct media-file URL** through CloudConvert. It does **not** directly extract/download media from YouTube. CloudConvert's `import/url` requires a URL from which it can actually retrieve a media file.

---

## 1. Project Overview

The project started as a YouTube Video Downloader concept and evolved into a Salesforce-based media-processing application.

The application currently has two logically separate workflows:

### Workflow A — YouTube metadata

```text
YouTube URL
     |
     v
Extract Video ID
     |
     v
YouTube Data API
     |
     v
Apex
     |
     v
LWC
     |
     v
Title / Thumbnail / Channel / Duration / Views
```

### Workflow B — Authorized media conversion

```text
Authorized direct media URL
     |
     v
Apex
     |
     v
CloudConvert API
     |
     +--> import/url
     |
     +--> convert
     |
     +--> export/url
     |
     v
Temporary download URL
     |
     v
LWC
```

The two workflows intentionally remain separate.

---

# 2. Main Features

## Current Features

- Salesforce Lightning Web Component UI
- YouTube URL input
- YouTube Video ID extraction
- Support for:
  - `youtube.com/watch?v=...`
  - `youtu.be/...`
  - `youtube.com/shorts/...`
- YouTube Data API integration
- Video metadata retrieval
- Thumbnail display
- Video title
- Channel name
- Description
- Duration
- View count
- Format selection
- Quality selection UI
- CloudConvert API integration
- Salesforce Named Credential
- Salesforce External Credential
- API-key authentication
- CloudConvert job creation
- CloudConvert asynchronous job polling
- Temporary export/download URL handling
- LWC loading/error/success states
- Apex test/debug workflow
- Salesforce CLI deployment workflow

---

# 3. Technology Stack

| Technology | Purpose |
|---|---|
| Salesforce | Main platform |
| Lightning Web Components | Frontend/UI |
| Apex | Backend/business logic |
| YouTube Data API v3 | YouTube metadata |
| CloudConvert API | Authorized media conversion |
| Named Credential | Secure API endpoint configuration |
| External Credential | Authentication configuration |
| Salesforce CLI | Development/deployment |
| VS Code | Code editing |
| PowerShell | CLI commands |
| JSON | API request/response format |

---

# 4. Prerequisites

Before starting, install/configure:

- Salesforce CLI
- VS Code
- Salesforce Extension Pack
- A Salesforce Developer/Agentforce-compatible org
- A Google Cloud project
- YouTube Data API v3 enabled
- YouTube API key
- CloudConvert account
- CloudConvert API key

Verify Salesforce CLI:

```powershell
sf --version
```

Authenticate to Salesforce:

```powershell
sf org login web
```

Check connected orgs:

```powershell
sf org list
```

---

# 5. Project Structure

A typical project structure:

```text
yt/
│
├── force-app/
│   └── main/
│       └── default/
│           │
│           ├── classes/
│           │   ├── YouTubeDownloaderController.cls
│           │   ├── YouTubeDownloaderController.cls-meta.xml
│           │   ├── YouTubeDownloaderControllerTest.cls
│           │   ├── DownloadServiceController.cls
│           │   ├── DownloadServiceController.cls-meta.xml
│           │   └── DownloadServiceControllerTest.cls
│           │
│           └── lwc/
│               └── ytDownload/
│                   ├── ytDownload.html
│                   ├── ytDownload.js
│                   ├── ytDownload.css
│                   └── ytDownload.js-meta.xml
│
├── scripts/
│   └── apex/
│       ├── testCallout.apex
│       ├── testCloudConvert.apex
│       ├── testCloudConvertJob.apex
│       └── checkCloudConvertJob.apex
│
├── sfdx-project.json
└── README.md
```

---

# 6. Salesforce Project Setup

Create a Salesforce DX project:

```powershell
sf project generate --name yt
```

Enter the project:

```powershell
cd yt
```

Authenticate:

```powershell
sf org login web
```

Set your target org:

```powershell
sf config set target-org=YOUR_ORG_USERNAME
```

Check:

```powershell
sf config get target-org
```

---

# 7. YouTube Data API Setup

## Step 1 — Create Google Cloud Project

Open Google Cloud Console.

Create a project for the application.

## Step 2 — Enable YouTube Data API v3

Go to:

```text
Google Cloud Console
→ APIs & Services
→ Library
→ YouTube Data API v3
→ Enable
```

## Step 3 — Create API Key

Go to:

```text
Google Cloud Console
→ APIs & Services
→ Credentials
→ Create Credentials
→ API Key
```

Copy the API key.

Do not commit it to GitHub.

---

# 8. Salesforce YouTube Authentication Architecture

The project uses Salesforce credentials instead of putting the API key directly in Apex.

Conceptually:

```text
Apex
 |
 | callout:YouTube_API
 v
Named Credential
 |
 v
External Credential
 |
 v
Authentication Parameter / API Key
 |
 v
Google YouTube API
```

This is preferable to hardcoding secrets in Apex.

---

# 9. YouTube Named Credential

Create a Named Credential:

```text
YouTube_API
```

Base URL:

```text
https://www.googleapis.com
```

The Apex endpoint uses:

```apex
callout:YouTube_API/youtube/v3/videos
```

---

# 10. YouTube External Credential

Create:

```text
YouTube_API_External
```

Configure its authentication parameter/principal according to the Salesforce UI available in your org.

The important concept is:

```text
External Credential
        |
        +-- Principal
        |
        +-- Authentication Parameter
```

A previous implementation issue occurred because the credential existed but Salesforce could not resolve the referenced credential field.

For example, if the authentication parameter is named:

```text
APIKey
```

the Apex credential reference must use that exact parameter name.

Do not confuse:

```text
Principal name
```

with:

```text
Authentication parameter name
```

---

# 11. YouTube Apex Controller

The main controller is:

```text
YouTubeDownloaderController.cls
```

Its responsibilities include:

1. Validate YouTube Video ID.
2. Call YouTube Data API.
3. Deserialize JSON.
4. Validate that a video exists.
5. Return a simple Apex response object to LWC.

The important public method is:

```apex
@AuraEnabled
public static YouTubeVideoResponse getYouTubeVideoInfo(String videoId)
```

---

# 12. YouTube API Request

The controller constructs:

```text
callout:YouTube_API/youtube/v3/videos
```

with:

```text
part=snippet,contentDetails,statistics
id=<VIDEO_ID>
```

The API provides:

### snippet

- title
- description
- channelTitle
- thumbnails

### contentDetails

- duration

### statistics

- viewCount

---

# 13. YouTube Response Models

The controller uses wrapper classes similar to:

```apex
public class YouTubeApiResponse {
    public List<YouTubeVideo> items;
}
```

```apex
public class YouTubeVideo {
    public String id;
    public YouTubeSnippet snippet;
    public YouTubeContentDetails contentDetails;
    public YouTubeStatistics statistics;
}
```

```apex
public class YouTubeSnippet {
    public String title;
    public String description;
    public String channelTitle;
    public YouTubeThumbnails thumbnails;
}
```

```apex
public class YouTubeThumbnails {
    public YouTubeThumbnail high;
}
```

```apex
public class YouTubeThumbnail {
    public String url;
}
```

```apex
public class YouTubeContentDetails {
    public String duration;
}
```

```apex
public class YouTubeStatistics {
    public String viewCount;
}
```

The simplified response returned to LWC is:

```apex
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
```

---

# 14. LWC — `ytDownload`

The frontend component is:

```text
force-app/main/default/lwc/ytDownload/
```

Files:

```text
ytDownload.html
ytDownload.js
ytDownload.css
ytDownload.js-meta.xml
```

---

# 15. LWC State

Important JavaScript variables:

```javascript
videoUrl = '';

mediaUrl = '';

videoInfo = null;

selectedFormat = 'mp4';

selectedQuality = '720p';

errorMessage = '';

successMessage = '';

isLoading = false;

isDownloading = false;
```

---

# 16. Why There Are Two URLs

This is one of the most important architectural details.

## `videoUrl`

Example:

```text
https://www.youtube.com/watch?v=VIDEO_ID
```

Purpose:

```text
YouTube metadata lookup
```

## `mediaUrl`

Example:

```text
https://example.com/video.mp4
```

Purpose:

```text
CloudConvert media import
```

A YouTube webpage is not automatically a direct media file.

Therefore:

```text
videoUrl != mediaUrl
```

---

# 17. YouTube Video ID Extraction

The LWC supports:

### Standard URL

```text
https://www.youtube.com/watch?v=VIDEO_ID
```

### Short URL

```text
https://youtu.be/VIDEO_ID
```

### Shorts

```text
https://www.youtube.com/shorts/VIDEO_ID
```

The method:

```javascript
extractVideoId(url)
```

uses JavaScript's:

```javascript
new URL(url)
```

to parse the URL.

---

# 18. Get Video Info Flow

The user enters:

```text
YouTube URL
```

Then clicks:

```text
Get Video Info
```

The LWC:

1. Validates the input.
2. Extracts the Video ID.
3. Calls:

```javascript
getYouTubeVideoInfo({
    videoId: videoId
})
```

4. Apex calls YouTube.
5. Apex returns metadata.
6. LWC displays the metadata.

---

# 19. CloudConvert Integration

The second controller is:

```text
DownloadServiceController.cls
```

It currently contains:

```apex
createDownload()
```

and:

```apex
checkDownloadStatus()
```

---

# 20. CloudConvert Named Credential

Create:

```text
CloudConvert_API
```

Base URL:

```text
https://api.cloudconvert.com/v2
```

Apex references it as:

```apex
callout:CloudConvert_API
```

For jobs:

```apex
callout:CloudConvert_API/jobs
```

For job status:

```apex
callout:CloudConvert_API/jobs/{jobId}
```

---

# 21. CloudConvert External Credential

Create:

```text
CloudConvert_API_External
```

Configure an authentication parameter for the API key.

Example parameter name used during development:

```text
APIKey
```

The custom Authorization header should reference the exact authentication parameter name.

Example:

```text
Bearer {!$Credential.CloudConvert_API_External.APIKey}
```

The exact names must match the names configured in Salesforce.

---

# 22. CloudConvert Authentication Problems Encountered

A number of errors were encountered during development.

## Error

```text
The callout couldn't access the endpoint.
You might not have the required permissions,
or the named credential "YouTube_API" might not exist.
```

### Cause

Named Credential / External Credential configuration was incomplete.

### Fix

Verify:

```text
Named Credential
        ↓
External Credential
        ↓
Principal
        ↓
Authentication Parameter
```

---

## Error

```text
We couldn't access the credential(s).
You might not have the required permissions,
or the external credential "CloudConvert_API_External"
might not exist.
```

### Cause

Salesforce could not resolve the External Credential.

### Fix

Verify the External Credential exists and the Named Credential references the correct External Credential.

---

## Error

```text
Field CloudConvert_API_External.CloudConvertAPI does not exist.
```

### Cause

The Apex credential expression referenced:

```text
CloudConvertAPI
```

while the actual authentication parameter was:

```text
APIKey
```

### Fix

Use the exact authentication parameter name.

---

# 23. CloudConvert Job Architecture

The current job uses three tasks.

```text
import-file
      ↓
convert-file
      ↓
export-file
```

### Import

```text
operation = import/url
```

This retrieves the source file.

### Convert

```text
operation = convert
```

This processes the imported media.

### Export

```text
operation = export/url
```

This produces a temporary downloadable URL.

---

# 24. CloudConvert Job Creation

The Apex method:

```apex
createDownload()
```

validates:

```text
mediaUrl
format
quality
```

Then creates a job.

Conceptually:

```text
POST /v2/jobs
```

The request contains:

```json
{
  "tasks": {
    "import-file": {
      "operation": "import/url",
      "url": "DIRECT_MEDIA_URL",
      "filename": "input.mp4"
    },
    "convert-file": {
      "operation": "convert",
      "input": "import-file",
      "output_format": "mp4"
    },
    "export-file": {
      "operation": "export/url",
      "input": "convert-file"
    }
  }
}
```

---

# 25. Why `filename` Matters

An error occurred:

```text
Task import-file: Invalid filename.
```

The original value was:

```text
input
```

CloudConvert required a valid filename with an extension.

The fix was:

```text
input.mp4
```

This is an important implementation detail.

---

# 26. CloudConvert Job Status

The LWC does not assume the conversion is immediate.

It receives:

```text
jobId
```

and calls:

```apex
checkDownloadStatus(jobId)
```

The LWC polls the job.

Current polling configuration:

```javascript
const maxAttempts = 20;
const delay = 3000;
```

That means approximately:

```text
20 × 3 seconds = 60 seconds
```

maximum polling time.

Possible states include:

```text
waiting
processing
finished
error
```

---

# 27. Successful Job Flow

When:

```text
status = finished
```

the controller extracts the exported file URL.

The LWC then opens:

```javascript
window.open(
    completed.downloadUrl,
    '_blank'
);
```

CloudConvert export URLs are temporary, so they should not be treated as permanent storage.

---

# 28. Important CloudConvert Errors Encountered

## `422 INVALID_DATA`

Example:

```text
Task import-file: Invalid filename.
```

### Fix

Use:

```text
input.mp4
```

instead of:

```text
input
```

---

## `404 DOWNLOAD_404`

Example:

```text
Download failed: HTTP error 404
```

### Meaning

CloudConvert could reach the host, but the requested file URL did not exist.

This occurred with an outdated/non-working test URL.

### Fix

Use a currently valid direct media URL.

---

## `403 DOWNLOAD_403`

Example:

```text
Download failed: HTTP error 403
```

### Meaning

CloudConvert reached the server, but the server refused CloudConvert's request.

This can happen when:

- hotlink protection is enabled
- authentication is required
- cookies are required
- user-agent restrictions exist
- automated/server-side requests are blocked

### Important

A URL working in Chrome does not necessarily mean CloudConvert can access it.

---

# 29. `INPUT_TASK_FAILED`

CloudConvert returned:

```text
convert-file:
INPUT_TASK_FAILED
```

and:

```text
export-file:
INPUT_TASK_FAILED
```

### Meaning

Those tasks were not the original problem.

They depended on:

```text
import-file
```

and `import-file` had already failed.

Example:

```text
import-file
    ↓
DOWNLOAD_403
    ↓
convert-file
    ↓
INPUT_TASK_FAILED
    ↓
export-file
    ↓
INPUT_TASK_FAILED
```

Always inspect the earliest failed task first.

---

# 30. Debugging CloudConvert Jobs

During development, the controller was temporarily modified to return:

```text
CloudConvert job failed:
<full job JSON>
```

This exposed the actual task error.

This is useful during development but should not remain in production because the response can be very large.

Production code should return a clean message such as:

```text
Unable to process the media file.
```

while detailed information goes into logs.

---

# 31. Current LWC Download Flow

The current JavaScript does:

```javascript
const result =
    await createDownload({
        mediaUrl: this.mediaUrl,
        format: this.selectedFormat,
        quality: this.selectedQuality
    });
```

Then:

```javascript
const completed =
    await this.waitForDownload(result.jobId);
```

Then:

```javascript
if (
    completed.status === 'finished' &&
    completed.downloadUrl
) {
    window.open(
        completed.downloadUrl,
        '_blank'
    );
}
```

---

# 32. Current UI

The UI contains:

## YouTube Video URL

```text
https://www.youtube.com/watch?v=...
```

Used for metadata.

## Get Video Info

Fetches:

- thumbnail
- title
- channel
- duration
- views
- description

## Authorized Media URL

Example:

```text
https://example.com/video.mp4
```

Used by CloudConvert.

## Format

Current options:

```text
MP4
MP3
```

## Quality

Current UI options:

```text
360p
480p
720p
1080p
```

> Note: the quality selector is currently a UI option. The Apex conversion request must explicitly pass the appropriate CloudConvert video/audio conversion parameters before the selected resolution actually changes the output.

## Process & Download

Starts the CloudConvert job and polls it.

---

# 33. Important Current Limitation

The current project is **not yet a direct YouTube-to-MP4 downloader**.

It is currently:

```text
YouTube URL
    ↓
YouTube metadata
```

plus:

```text
Authorized direct media URL
    ↓
CloudConvert
    ↓
Converted file
```

This distinction is intentional.

CloudConvert cannot simply receive:

```text
https://www.youtube.com/watch?v=...
```

as an `import/url` source and automatically extract the underlying YouTube media.

---

# 34. Why We Do Not Treat YouTube Page URLs as Media URLs

A YouTube URL such as:

```text
https://www.youtube.com/watch?v=VIDEO_ID
```

is an HTML webpage.

CloudConvert expects something closer to:

```text
https://example.com/video.mp4
```

which directly returns a media file.

Therefore:

```text
YouTube webpage URL
        !=
Direct MP4 URL
```

---

# 35. Security

## Never commit API keys

Do not put API keys into:

```text
Apex source code
JavaScript
HTML
GitHub
README
```

Use:

```text
Salesforce External Credential
```

for secrets.

---

# 36. `.gitignore`

Ensure sensitive/local files are excluded.

Example:

```gitignore
.sfdx/
.vscode/
node_modules/
.env
*.log
```

Do not store API keys in `.env` files that are committed to GitHub.

---

# 37. Salesforce CLI Deployment

Deploy the Apex controller first:

```powershell
sf project deploy start --source-dir force-app/main/default/classes/DownloadServiceController.cls --target-org YOUR_ORG
```

Then deploy LWC:

```powershell
sf project deploy start --source-dir force-app/main/default/lwc/ytDownload --target-org YOUR_ORG
```

For a full project:

```powershell
sf project deploy start --target-org YOUR_ORG
```

---

# 38. Why Apex Must Be Deployed Before LWC

If the LWC contains:

```javascript
import createDownload
    from '@salesforce/apex/DownloadServiceController.createDownload';
```

Salesforce must already know that the Apex method exists.

Otherwise deployment can fail with:

```text
Unable to find Apex action method referenced as
'DownloadServiceController.createDownload'
```

Recommended order:

```text
Apex
 ↓
Apex tests
 ↓
LWC
 ↓
UI testing
```

---

# 39. Execute Anonymous Apex

Run:

```powershell
sf apex run --file scripts/apex/testCallout.apex --target-org YOUR_ORG
```

This was used to verify the YouTube API callout.

---

# 40. Testing the YouTube API

A successful response looked like:

```text
User ID: 1
Post ID: 1
Title: ...
Body: ...
```

This was initially tested against JSONPlaceholder to prove that Salesforce callouts were working.

That test was useful for verifying:

```text
Apex
 ↓
HTTP
 ↓
Named Credential / endpoint
 ↓
External API
```

before moving to YouTube.

---

# 41. Testing YouTube Data API

The final YouTube controller returns:

```text
videoId
title
description
channelTitle
thumbnailUrl
duration
viewCount
```

The LWC uses these values to populate the video information card.

---

# 42. Apex Test Classes

The project also contains tests such as:

```text
YouTubeDownloaderControllerTest
DownloadServiceControllerTest
```

Tests should cover:

### Valid input

```text
Valid URL
Valid format
Valid quality
```

### Invalid input

```text
Empty URL
Empty format
Empty quality
Empty Video ID
Empty Job ID
```

### Callouts

Use:

```apex
HttpCalloutMock
```

instead of making real external API requests in unit tests.

---

# 43. Important Salesforce Test Error

An earlier test expected:

```text
Format is required.
```

but received:

```text
Script-thrown exception
```

### Lesson

`AuraHandledException` can behave differently in Apex tests than expected.

Tests should verify the exception behavior appropriately rather than assuming the exception message will always appear exactly as expected.

---

# 44. Common Apex Syntax Mistakes Encountered

An earlier compilation error was:

```text
static can only be used on methods of a top level type
```

### Cause

A `static` method was accidentally placed inside another nested class/block.

### Rule

A controller method intended for LWC should be directly inside the top-level Apex class:

```apex
public with sharing class MyController {

    @AuraEnabled
    public static String myMethod() {
        ...
    }
}
```

---

# 45. Nested Wrapper Classes

Nested classes are fine for DTO/wrapper objects:

```apex
public class VideoResponse {
    ...
}
```

But do not accidentally place top-level `@AuraEnabled static` controller methods inside those wrapper classes.

---

# 46. API Error Debugging Strategy

When an API fails:

### Step 1

Check HTTP status:

```text
200
201
400
401
403
404
422
500
```

### Step 2

Print response body.

### Step 3

Find the earliest failed operation.

For CloudConvert:

```text
import
 ↓
convert
 ↓
export
```

If import fails, ignore downstream `INPUT_TASK_FAILED` errors until import is fixed.

---

# 47. Recommended Debug Logs

During development:

```apex
System.debug(
    'STATUS: ' +
    response.getStatusCode()
);

System.debug(
    'BODY: ' +
    response.getBody()
);
```

For job status:

```apex
System.debug(
    'CLOUDCONVERT STATUS: ' +
    status
);

System.debug(
    'CLOUDCONVERT JOB RESPONSE: ' +
    JSON.serializePretty(job)
);
```

Remove sensitive information from logs before production.

---

# 48. Production Architecture Recommendation

The current LWC waits for CloudConvert from JavaScript.

That is acceptable for a prototype but isn't ideal for a production Salesforce application.

A better architecture is:

```text
LWC
 ↓
Apex
 ↓
Create CloudConvert Job
 ↓
Return Job ID
 ↓
LWC polls status
```

or, for more complex workflows:

```text
LWC
 ↓
Apex
 ↓
Queueable Apex
 ↓
CloudConvert
 ↓
Job status
 ↓
Persistent job record
 ↓
LWC refresh
```

---

# 49. Recommended Future Database Model

Create a custom object such as:

```text
Media_Job__c
```

Suggested fields:

```text
Name
Job_Id__c
Source_Url__c
Format__c
Quality__c
Status__c
Download_Url__c
Error_Message__c
Created_By__c
Created_Date__c
```

Then:

```text
LWC
 ↓
Create Media Job record
 ↓
Queueable Apex
 ↓
CloudConvert
 ↓
Update Media Job
 ↓
LWC reads status
```

This gives you persistent job history.

---

# 50. Recommended Status Values

Use:

```text
QUEUED
PROCESSING
FINISHED
ERROR
CANCELLED
```

instead of exposing CloudConvert's raw status everywhere.

---

# 51. Future UI Improvements

Add:

- Progress bar
- Job status
- Estimated processing state
- Cancel button
- Download history
- Recent downloads
- File size
- Output filename
- Toast notifications
- Better responsive design
- Dark mode
- Error details modal
- Retry button

---

# 52. Future Downloader Architecture

If the project is eventually expanded into a true downloader, the architecture should include a **legitimate/authorized media-resolution service** that produces a direct media URL.

Conceptually:

```text
YouTube URL
      ↓
Validate URL
      ↓
Resolve authorized media source
      ↓
Direct media URL
      ↓
CloudConvert
      ↓
Conversion
      ↓
Download
```

The media-resolution layer must comply with the source platform's terms, access controls, and applicable rights.

---

# 53. Quality Conversion

Currently:

```text
selectedQuality
```

is passed from LWC to Apex, but the CloudConvert conversion task currently only specifies:

```text
output_format
```

To properly support:

```text
360p
480p
720p
1080p
```

the conversion task must include the appropriate video codec/resolution settings supported by CloudConvert.

This should be implemented after the basic import → convert → export workflow is proven.

---

# 54. MP3 Conversion

For MP3, the workflow needs audio-specific conversion settings.

The frontend currently provides:

```text
MP3
```

but production-quality MP3 conversion should also define appropriate audio settings such as codec/bitrate where supported.

---

# 55. Testing Checklist

## Salesforce

- [ ] Salesforce CLI installed
- [ ] Org authenticated
- [ ] Correct target org configured
- [ ] Apex deployed
- [ ] LWC deployed
- [ ] LWC added to Lightning page

## YouTube

- [ ] Google Cloud project created
- [ ] YouTube Data API enabled
- [ ] API key created
- [ ] External Credential configured
- [ ] Named Credential configured
- [ ] YouTube API callout succeeds

## CloudConvert

- [ ] CloudConvert account created
- [ ] API key created
- [ ] External Credential created
- [ ] Authentication parameter configured
- [ ] Named Credential configured
- [ ] Apex can create a job
- [ ] Job can be queried
- [ ] Import succeeds
- [ ] Conversion succeeds
- [ ] Export succeeds
- [ ] Download URL returned

## LWC

- [ ] YouTube URL input works
- [ ] Get Video Info works
- [ ] Thumbnail appears
- [ ] Title appears
- [ ] Channel appears
- [ ] Duration appears
- [ ] Views appear
- [ ] Authorized Media URL works
- [ ] Format selection works
- [ ] Quality selection works
- [ ] Processing state appears
- [ ] Error state appears
- [ ] Download URL opens

---

# 56. Troubleshooting Table

| Error | Likely Cause | Fix |
|---|---|---|
| `NoDefaultEnvError` | No Salesforce target org | Configure target org |
| `Unauthorized endpoint` | Endpoint not authorized | Use Named Credential or Remote Site Settings |
| `Named Credential might not exist` | Wrong/missing Named Credential | Verify exact name |
| `External Credential might not exist` | Missing/wrong External Credential | Verify relationship |
| `Field ... does not exist` | Wrong credential parameter name | Use exact authentication parameter name |
| `Unexpected token 'void'` | Apex syntax/class structure error | Check method/class nesting |
| `Unexpected token 'VideoApiResponse'` | Invalid method/class declaration | Check Apex syntax |
| `Unable to find Apex action method` | Apex not deployed before LWC | Deploy Apex first |
| `Invalid filename` | Imported filename lacks extension | Use `input.mp4` etc. |
| `DOWNLOAD_404` | Source URL does not exist | Use a valid direct media URL |
| `DOWNLOAD_403` | Source server blocks CloudConvert | Use an accessible authorized source |
| `INPUT_TASK_FAILED` | Previous task failed | Inspect the earliest failed task |
| `Media processing failed` | Job status is `error` | Inspect CloudConvert job response |
| `Please enter a valid YouTube URL` | URL parsing failed | Use supported YouTube URL format |
| `Video ID is required` | Empty/invalid Video ID | Validate URL |

---

# 57. Useful CLI Commands

### Check orgs

```powershell
sf org list
```

### Deploy full project

```powershell
sf project deploy start --target-org YOUR_ORG
```

### Deploy Apex

```powershell
sf project deploy start --source-dir force-app/main/default/classes --target-org YOUR_ORG
```

### Deploy one Apex class

```powershell
sf project deploy start --source-dir force-app/main/default/classes/DownloadServiceController.cls --target-org YOUR_ORG
```

### Deploy LWC

```powershell
sf project deploy start --source-dir force-app/main/default/lwc/ytDownload --target-org YOUR_ORG
```

### Run Anonymous Apex

```powershell
sf apex run --file scripts/apex/testCallout.apex --target-org YOUR_ORG
```

### Run Apex tests

```powershell
sf apex run test --class-names DownloadServiceControllerTest --result-format human --synchronous --target-org YOUR_ORG
```

---

# 58. Development Order

The recommended development sequence is:

```text
1. Salesforce project
        ↓
2. Basic LWC
        ↓
3. Apex controller
        ↓
4. Basic API callout
        ↓
5. Named Credential
        ↓
6. External Credential
        ↓
7. YouTube API
        ↓
8. Video metadata
        ↓
9. CloudConvert credential
        ↓
10. CloudConvert job creation
        ↓
11. CloudConvert job status
        ↓
12. Import
        ↓
13. Convert
        ↓
14. Export
        ↓
15. Download URL
        ↓
16. LWC integration
        ↓
17. Tests
        ↓
18. Persistent job history
        ↓
19. Production hardening
```

---

# 59. Current Project Status

At the current stage:

```text
Salesforce project                    ✅
LWC UI                                ✅
YouTube URL validation                ✅
Video ID extraction                   ✅
YouTube API                           ✅
YouTube metadata                     ✅
YouTube Named Credential              ✅
YouTube External Credential           ✅
CloudConvert account                  ✅
CloudConvert API key                  ✅
CloudConvert Named Credential         ✅
CloudConvert External Credential      ✅
CloudConvert job creation             ✅
CloudConvert job polling              ✅
CloudConvert export handling          ✅
Direct media import testing           ⚠️
Quality conversion                    ⚠️
True YouTube media resolution         ❌
Production downloader                 ❌
```

The remaining work should focus on providing a valid, authorized direct media source and then completing the conversion parameters and production architecture.

---

# 60. Learning Outcomes

This project is useful for learning:

### Salesforce

- LWC
- Apex
- `@AuraEnabled`
- Named Credentials
- External Credentials
- Callouts
- HTTP requests
- JSON serialization/deserialization
- Apex wrapper classes
- Apex testing
- `HttpCalloutMock`
- Salesforce CLI
- Metadata deployment

### APIs

- REST APIs
- Authentication
- API keys
- HTTP status codes
- JSON payloads
- Asynchronous APIs
- Job polling
- Error handling

### Frontend

- JavaScript async/await
- Promises
- Input handling
- State management
- Loading states
- Error states
- Dynamic UI

### Backend Architecture

- API abstraction
- DTO/wrapper objects
- Asynchronous processing
- Job tracking
- External service integration
- Secure credential management

---

# 61. GitHub Recommendations

Do not commit:

```text
API keys
passwords
access tokens
private credentials
debug logs containing secrets
```

The README should explain the setup but never contain the real secret values.

Recommended repository sections:

```text
README.md
force-app/
scripts/
sfdx-project.json
.gitignore
```

---

# 62. License and Usage

Before publishing or deploying a downloader that processes content from third-party platforms, verify:

- platform terms
- content ownership
- copyright permissions
- API usage requirements
- acceptable-use policies

Only process media that you are authorized to download or convert.

---

# 63. Final Architecture

The current project can be represented as:

```text
                         SALESFORCE
┌─────────────────────────────────────────────────────┐
│                                                     │
│                    LWC UI                           │
│                                                     │
│  YouTube URL                                        │
│       │                                             │
│       ▼                                             │
│  Get Video Info                                     │
│       │                                             │
│       ▼                                             │
│  YouTubeDownloaderController                       │
│       │                                             │
│       ▼                                             │
│  YouTube Named Credential                           │
│       │                                             │
└───────┼─────────────────────────────────────────────┘
        │
        ▼
   YouTube Data API
        │
        ▼
   Video Metadata
        │
        └─────────────────────┐
                              │
                              ▼
                     LWC Video Card
                              │
                              ▼
                    Authorized Media URL
                              │
                              ▼
                  DownloadServiceController
                              │
                              ▼
                   CloudConvert Named
                       Credential
                              │
                              ▼
                       CloudConvert
                              │
                  ┌───────────┴───────────┐
                  │                       │
             import/url               convert
                  │                       │
                  └───────────┬───────────┘
                              │
                              ▼
                         export/url
                              │
                              ▼
                      Temporary URL
                              │
                              ▼
                         LWC Download
```

---

# 64. Conclusion

This project demonstrates a practical Salesforce integration involving:

```text
LWC
+
Apex
+
YouTube Data API
+
Named Credentials
+
External Credentials
+
CloudConvert
+
REST APIs
+
Asynchronous jobs
```

The most important architectural lesson is that **metadata retrieval and media conversion are separate responsibilities**.

The current project successfully establishes the Salesforce/API foundation and the CloudConvert job workflow. The next engineering phase is to provide a valid authorized direct media source, correctly apply output quality/format settings, add robust automated tests, and move long-running processing into a production-friendly asynchronous architecture.

---

## Useful Documentation

- Salesforce LWC documentation: https://developer.salesforce.com/docs/platform/lwc/overview
- Salesforce Apex documentation: https://developer.salesforce.com/docs/atlas.en-us.apexcode.meta/apexcode/
- Salesforce Named Credentials: https://developer.salesforce.com/docs/platform/named-credentials/overview
- YouTube Data API: https://developers.google.com/youtube/v3
- CloudConvert API: https://cloudconvert.com/docs/api-reference
- CloudConvert jobs: https://cloudconvert.com/docs/api-reference/jobs
- CloudConvert import URL: https://cloudconvert.com/docs/api-reference/import#operation-import-url

---

## Author

**Yash**

Salesforce + LWC + Apex + API Integration Project

