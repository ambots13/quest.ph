# quest.ph App

## Project Overview

quest.ph is a platform designed to connect freelancers and clients, facilitating project collaboration and management. This application serves as the mobile and web frontend for the quest.ph ecosystem.

### Tech Stack

*   **Frontend:** Flutter (Mobile & Web)
*   **Backend:** NestJS (running on Google Cloud Run)
*   **Database:** Cloud Firestore
*   **Authentication:** Firebase Authentication

## Features

### Implemented Features

*   **User Authentication (Email/Password):** Users can register and log in using their email and password.
*   **Email Verification:** New users receive an email verification link upon registration. Access to the main application is restricted until the email is verified.
*   **Job Application and Sorting:**
    *   **Sorted Application List:** Implemented a correctly sorted "My Applications" screen for freelancers, showing the most recently applied-for jobs first.
    *   **New Data Model:** Created a new top-level `applications` collection in Firestore to properly track application timestamps and enable sorting.
    *   **Backend Refactor:** Updated the `JobService` and the corresponding backend Cloud Function to use the new `applications` collection.
    *   **Infrastructure as Code:** Defined the required Firestore composite index in OpenTofu, ensuring the infrastructure is version-controlled.
    *   **Streamlined Deployments:** Added new Nx commands (`deploy-rules`, `tofu-init`, `tofu-apply`) to simplify the deployment of Firestore rules and OpenTofu configurations.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Local Development

This project uses Nx to manage local development for both the frontend and backend applications.

### Run Backend Locally

To run the NestJS backend locally:

```bash
npx nx run quest.ph-nestjs-api:serve
```

### Run Frontend Locally

To run the Flutter web application locally:

```bash
npx nx run quest.ph-flutter-app:serve
```

## Deployment

This project uses Nx to streamline the deployment process for both the frontend and backend applications. The deployment commands automatically incorporate the necessary build steps before deployment.

### Deploy Backend

To deploy the NestJS backend to Google Cloud Run:

```bash
npx nx run quest.ph-nestjs-api:deploy --configuration=production
```

This command will:
1.  Build the Docker image for the backend.
2.  Tag the Docker image for Google Container Registry (GCR).
3.  Push the Docker image to GCR.
4.  Deploy the image to Google Cloud Run.

### Deploy Frontend

To deploy the Flutter web application to Firebase Hosting:

```bash
npx nx run quest.ph-flutter-app:deploy
```

This command will:
1.  Build the Flutter web application.
2.  Deploy the built application to Firebase Hosting.

### Deploy Mobile App

To deploy the Flutter mobile application to Firebase App Distribution for testing:

```bash
./deploy.sh <platform>
```

Replace `<platform>` with either `android` or `ios`.

**Android:**

```bash
./deploy.sh android
```

This will build the Android App Bundle and upload it to Firebase App Distribution.

**iOS:**

```bash
./deploy.sh ios
```

This will build the iOS app and upload it to Firebase App Distribution.

## Manual Setup Steps

This section provides a word-for-word record of the manual instructions given during the setup and migration process. These steps are crucial for replicating the environment and ensuring proper functionality.

### Phase 1: Initial Project Setup and Migration

#### 1.1 Create a new Google Cloud Project

*   **Instruction:** "Please create a new Google Cloud project named 'quest-ph'."
*   **Context:** This was the initial attempt to create the project. It failed due to quota issues, leading to subsequent steps to resolve the quota.
*   **Verification:** The project `quest-ph` was eventually created successfully.

#### 1.2 Enable Artifact Registry API

*   **Action:** Enable the Artifact Registry API for your Google Cloud project.
*   **Instructions:**
    1.  Visit the following URL: [https://console.developers.google.com/apis/api/artifactregistry.googleapis.com/overview?project=365339645761](https://console.developers.google.com/apis/api/artifactregistry.googleapis.com/overview?project=365339645761)
    2.  Click the "Enable" button.
*   **Verification:** Confirm that the Artifact Registry API is enabled for your `quest-ph` project.

#### 1.3 Enable Billing for the Google Cloud Project

*   **Instruction:** "You must manually associate a billing account with your new project in the Google Cloud Console. This is required to use most services, including Firebase and Cloud Run. Go to the [Google Cloud Billing Console](https://console.cloud.google.com/billing). Select the project `quest-ph`. Follow the instructions to link a billing account or set up a new one."
*   **Verification:** Billing was confirmed to be enabled for the `quest-ph` project.

#### 1.4 Add Firebase to the Google Cloud Project

*   **Instruction:** "Go to the [Firebase Console](https://console.firebase.google.com/). Click 'Add project' and select your existing `quest-ph` Google Cloud project from the dropdown. Follow the on-screen instructions to complete the Firebase project creation."
*   **Verification:** The `quest-ph` project was visible and accessible in the Firebase Console.

#### 1.5 Create Firestore Database

*   **Instruction:** "Go to the [Firebase Console](https://console.firebase.google.com/) and select your `quest-ph` project. In the main navigation, click on **Firestore Database**. Click the **'Create database'** button. A wizard will appear. When asked for a location, choose **`asia-southeast1`**. When asked for security rules, select **'Start in production mode'**. Click **'Enable'**."
*   **Verification:** The Firestore database was confirmed to be provisioned and accessible.

#### 1.6 Enable Secret Manager API

*   **Instruction:** "Please enable it by visiting the following URL and clicking the 'Enable' button: [https://console.developers.google.com/apis/api/secretmanager.googleapis.com/overview?project=quest-ph](https://console.developers.google.com/apis/api/secretmanager.googleapis.com/overview?project=quest-ph)"
*   **Verification:** The Secret Manager API was confirmed to be enabled.

#### 1.7 Update Firebase Admin SDK Service Account Key

*   **Instruction:** "The best and most secure practice is to generate a completely new key from your new `quest-ph` project in the Firebase console. Go to **Project settings** in your `quest-ph` Firebase project. Navigate to the **Service accounts** tab. Click the **Generate new private key** button. This will download a JSON file (e.g., `quest-ph-firebase-adminsdk-fbsvc-xxxx.json`). Copy the entire content of this downloaded JSON file. Open the file `apps/quest.ph-nestjs-api/firebase-admin-key.json` in your local project. Replace the entire content of this file with the content you copied from the newly downloaded key."
*   **Context:** User downloaded the file and placed it in the root directory, from where it was read and written to the correct location.
*   **Verification:** The `apps/quest.ph-nestjs-api/firebase-admin-key.json` file was updated with the new service account key.

#### 1.8 Add Service Account Secret to Secret Manager

*   **Instruction:** "Ensure you have the `gcloud` CLI installed and authenticated to your Google Cloud account. Run the following command in your terminal to create the secret: `gcloud secrets create firebase-admin-key --project=quest-ph --replication-policy="automatic"`. Create a temporary file (e.g., `temp_key.json`) and paste the content of the `firebase-admin-key.json` you downloaded in step 1.6 into it. Run the following command to add a version to the secret: `gcloud secrets versions add firebase-admin-key --project=quest-ph --data-file=/path/to/your/temp_key.json`. Delete the `temp_key.json` file after successful execution."
*   **Verification:** The secret `firebase-admin-key` was confirmed to exist and have a version in Google Secret Manager.

#### 1.9 Add Firebase Authentication Admin Role to Service Account

*   **Instruction:** "Go to the [Google Cloud Console](https://console.cloud.google.com/). Ensure you have selected your `quest-ph` project. In the navigation menu, go to **IAM & Admin** > **IAM**. Find the service account with the email: `firebase-adminsdk-fbsvc@quest-ph.iam.gserviceaccount.com`. Click the pencil icon to edit its roles. Click 'Add another role' and search for **'Firebase Authentication Admin'**. Select the role and click 'Save'."
*   **Verification:** The service account was confirmed to have the "Firebase Authentication Admin" role.

#### 1.10 Register Firebase Web App

*   **Instruction:** "Go to the [Firebase Console](https://console.firebase.google.com/) and select your `quest-ph` project. Click the gear icon next to **Project Overview** to go to **Project settings**. Scroll down to the **'Your apps'** section. Click the **'Add app'** button. Select the **'Web'** icon (</>). Give your web app a nickname (e.g., 'Quest.ph Web App') and click **'Register app'**. Firebase will then display the SDK setup instructions. Please copy the entire `firebaseConfig` object (it will contain `apiKey`, `appId`, `projectId`, etc.) and paste it here. Open the file `apps/quest.ph-flutter-app/lib/firebase_options.dart` in your local project. Locate the `static const FirebaseOptions web = FirebaseOptions(...)` block. Replace the entire content of this `web` block with the `firebaseConfig` object you copied, ensuring the Dart syntax is correct (e.g., using single quotes for strings)."
*   **Verification:** The `firebase_options.dart` file was updated with the correct web app configuration.

#### 1.11 Enable Firebase Authentication (Email/Password)

*   **Instruction:** "Go to the [Firebase Console](https://console.firebase.google.com/) and select your `quest-ph` project. In the left-hand menu, click on **Authentication**. If you see a 'Get started' button, click it. Once you are on the **'Sign-in method'** tab, find **'Email/Password'** in the list. Click the pencil icon next to it and **enable it**. Make sure to save your changes."
*   **Verification:** Email/Password was confirmed to be enabled as a sign-in provider.

#### 1.12 Backend URL Update (Flutter)

*   **Action:** Update the Flutter application's backend base URL for local development.
*   **Instructions:**
    1.  Open the file `apps/quest.ph-flutter-app/lib/services/api_service.dart`.
    2.  Locate the line: `static const String baseUrl = 'https://quest.ph-backend-342229165224.asia-southeast1.run.app';`
    3.  Change it to: `static const String baseUrl = 'http://127.0.0.1:3000';`
    4.  Open the file `apps/quest.ph-flutter-app/lib/services/job_service.dart`.
    5.  Locate the line: `final String _baseUrl = 'https://quest.ph-backend-342229165224.asia-southeast1.run.app/jobs';`
    6.  Change it to: `final String _baseUrl = 'http://127.0.0.1:3000/jobs';`
    7.  Open the file `apps/quest.ph-flutter-app/lib/screens/dev_mode_screen.dart`.
    8.  Locate the line: `final url = Uri.parse('https://quest.ph-backend-342229165224.asia-southeast1.run.app/auth/custom-token');`
    9.  Change it to: `final url = Uri.parse('http://127.0.0.1:3000/auth/custom-token');`
*   **Verification:** Confirm that all three files now point to `http://127.0.0.1:3000` (or the specific path).

#### 1.13 Flutter Android Configuration Update

*   **Action:** Update the `google-services.json` file for the Android Flutter application.
*   **Instructions:**
    1.  Go to the [Firebase Console](https://console.firebase.google.com/) and select your `quest.ph` project.
    2.  Go to **Project settings** (gear icon) > **General**.
    3.  Scroll down to the **'Your apps'** section and click on your Android app (e.g., `com.example.quest.ph_app`).
    4.  Click the **`google-services.json`** button to download the file.
    5.  **Copy the entire content** of this downloaded JSON file.
    6.  Open the file `apps/quest.ph-flutter-app/android/app/google-services.json` in your local project.
    7.  **Replace the entire content** of this file with the content you copied from the newly downloaded file.
*   **Verification:** The `google-services.json` file should now contain the correct configuration for the `quest-ph` project.

#### 1.14 Flutter iOS Configuration Update (Optional for Ubuntu users)

*   **Action:** Update the `GoogleService-Info.plist` file for the iOS Flutter application.
*   **Instructions:**
    1.  Go to the [Firebase Console](https://console.firebase.google.com/) and select your `quest.ph` project.
    2.  Go to **Project settings** (gear icon) > **General**.
    3.  Scroll down to the **'Your apps'** section and click on your iOS app.
    4.  Click the **`GoogleService-Info.plist`** button to download the file.
    5.  **Copy the entire content** of this downloaded XML file.
    6.  Open the file `apps/quest.ph-flutter-app/ios/Runner/GoogleService-Info.plist` in your local project.
    7.  **Replace the entire content** of this file with the content you copied from the newly downloaded file.
*   **Verification:** The `GoogleService-Info.plist` file should now contain the correct configuration for the `quest-ph` project.

#### 1.15 Update `nx.json` Deployment Commands

*   **Action:** Update the Docker image and Cloud Run deployment commands in `nx.json` to use the new `quest-ph` project ID.
*   **Instructions:**
    1.  Open the file `nx.json` in the root of your project.
    2.  Locate the `deploy` target for `quest.ph-nestjs-api`.
    3.  Within the `commands` array, update the following lines:
        *   `"docker tag quest-ph-backend gcr.io/up2you-app/quest-ph-backend"` to `"docker tag quest-ph-backend gcr.io/quest-ph/quest-ph-backend"`
        *   `"docker push gcr.io/up2you-app/quest-ph-backend"` to `"docker push gcr.io/quest-ph/quest-ph-backend"`
        *   `"gcloud run deploy quest-ph-backend --image gcr.io/up2you-app/quest-ph-backend --platform managed --region asia-southeast1 --allow-unauthenticated"` to `"gcloud run deploy quest-ph-backend --image gcr.io/quest-ph/quest-ph-backend --platform managed --region asia-southeast1 --allow-unauthenticated"`
*   **Verification:** Confirm the `nx.json` file now uses `gcr.io/quest-ph/quest-ph-backend` for Docker image and Cloud Run deployments.

# quest.ph App

## Project Overview

quest.ph is a platform designed to connect freelancers and clients, facilitating project collaboration and management. This application serves as the mobile and web frontend for the quest.ph ecosystem.

### Tech Stack

*   **Frontend:** Flutter (Mobile & Web)
*   **Backend:** NestJS (running on Google Cloud Run)
*   **Database:** Cloud Firestore
*   **Authentication:** Firebase Authentication

## Features

### Implemented Features

*   **User Authentication (Email/Password):** Users can register and log in using their email and password.
*   **Email Verification:** New users receive an email verification link upon registration. Access to the main application is restricted until the email is verified.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Local Development

This project uses Nx to manage local development for both the frontend and backend applications.

### Run Backend Locally

To run the NestJS backend locally:

```bash
npx nx run quest.ph-nestjs-api:serve
```

### Run Frontend Locally

To run the Flutter web application locally against the local backend, use the following command:

```bash
npx nx run quest.ph-flutter-app:serve
```

To run the Flutter web application locally against the production backend, use the following command:

```bash
npx nx run quest.ph-flutter-app:serve:prod
```

## Deployment

This project uses Nx to streamline the deployment process for both the frontend and backend applications. The deployment commands automatically incorporate the necessary build steps before deployment.

### Deploy Backend

To deploy the NestJS backend to Google Cloud Run:

```bash
npx nx run quest.ph-nestjs-api:deploy --configuration=production
```

This command will:
1.  Build the Docker image for the backend.
2.  Tag the Docker image for Google Container Registry (GCR).
3.  Push the Docker image to GCR.
4.  Deploy the image to Google Cloud Run.

### Deploy Frontend

To deploy the Flutter web application to Firebase Hosting:

```bash
npx nx run quest.ph-flutter-app:deploy
```

This command will:
1.  Build the Flutter web application.
2.  Deploy the built application to Firebase Hosting.

### Deploy Mobile App

To deploy the Flutter mobile application to Firebase App Distribution for testing:

```bash
./deploy.sh <platform>
```

Replace `<platform>` with either `android` or `ios`.

**Android:**

```bash
./deploy.sh android
```

This will build the Android App Bundle and upload it to Firebase App Distribution.

**iOS:**

```bash
./deploy.sh ios
```

This will build the iOS app and upload it to Firebase App Distribution.

## Troubleshooting

### `net::ERR_BLOCKED_BY_CLIENT`

This error may occur if you have an ad blocker or browser extension that is blocking requests to the Firestore API. To resolve this issue, please disable your ad blocker for the application's domain.

## Manual Setup Steps

This section provides a word-for-word record of the manual instructions given during the setup and migration process. These steps are crucial for replicating the environment and ensuring proper functionality.

### Phase 1: Initial Project Setup and Migration

#### 1.1 Create a new Google Cloud Project

*   **Instruction:** "Please create a new Google Cloud project named 'quest-ph'."
*   **Context:** This was the initial attempt to create the project. It failed due to quota issues, leading to subsequent steps to resolve the quota.
*   **Verification:** The project `quest-ph` was eventually created successfully.

#### 1.2 Enable Artifact Registry API

*   **Action:** Enable the Artifact Registry API for your Google Cloud project.
*   **Instructions:**
    1.  Visit the following URL: [https://console.developers.google.com/apis/api/artifactregistry.googleapis.com/overview?project=365339645761](https://console.developers.google.com/apis/api/artifactregistry.googleapis.com/overview?project=365339645761)
    2.  Click the "Enable" button.
*   **Verification:** Confirm that the Artifact Registry API is enabled for your `quest-ph` project.

#### 1.3 Enable Billing for the Google Cloud Project

*   **Instruction:** "You must manually associate a billing account with your new project in the Google Cloud Console. This is required to use most services, including Firebase and Cloud Run. Go to the [Google Cloud Billing Console](https://console.cloud.google.com/billing). Select the project `quest-ph`. Follow the instructions to link a billing account or set up a new one."
*   **Verification:** Billing was confirmed to be enabled for the `quest-ph` project.

#### 1.4 Add Firebase to the Google Cloud Project

*   **Instruction:** "Go to the [Firebase Console](https://console.firebase.google.com/). Click 'Add project' and select your existing `quest-ph` Google Cloud project from the dropdown. Follow the on-screen instructions to complete the Firebase project creation."
*   **Verification:** The `quest-ph` project was visible and accessible in the Firebase Console.

#### 1.5 Create Firestore Database

*   **Instruction:** "Go to the [Firebase Console](https://console.firebase.google.com/) and select your `quest-ph` project. In the main navigation, click on **Firestore Database**. Click the **'Create database'** button. A wizard will appear. When asked for a location, choose **`asia-southeast1`**. When asked for security rules, select **'Start in production mode'**. Click **'Enable'**."
*   **Verification:** The Firestore database was confirmed to be provisioned and accessible.

#### 1.6 Enable Secret Manager API

*   **Instruction:** "Please enable it by visiting the following URL and clicking the 'Enable' button: [https://console.developers.google.com/apis/api/secretmanager.googleapis.com/overview?project=quest-ph](https://console.developers.google.com/apis/api/secretmanager.googleapis.com/overview?project=quest-ph)"
*   **Verification:** The Secret Manager API was confirmed to be enabled.

#### 1.7 Update Firebase Admin SDK Service Account Key

*   **Instruction:** "The best and most secure practice is to generate a completely new key from your new `quest-ph` project in the Firebase console. Go to **Project settings** in your `quest-ph` Firebase project. Navigate to the **Service accounts** tab. Click the **Generate new private key** button. This will download a JSON file (e.g., `quest-ph-firebase-adminsdk-fbsvc-xxxx.json`). Copy the entire content of this downloaded JSON file. Open the file `apps/quest.ph-nestjs-api/firebase-admin-key.json` in your local project. Replace the entire content of this file with the content you copied from the newly downloaded key."
*   **Context:** User downloaded the file and placed it in the root directory, from where it was read and written to the correct location.
*   **Verification:** The `apps/quest.ph-nestjs-api/firebase-admin-key.json` file was updated with the new service account key.

#### 1.8 Add Service Account Secret to Secret Manager

*   **Instruction:** "Ensure you have the `gcloud` CLI installed and authenticated to your Google Cloud account. Run the following command in your terminal to create the secret: `gcloud secrets create firebase-admin-key --project=quest-ph --replication-policy="automatic"`. Create a temporary file (e.g., `temp_key.json`) and paste the content of the `firebase-admin-key.json` you downloaded in step 1.6 into it. Run the following command to add a version to the secret: `gcloud secrets versions add firebase-admin-key --project=quest-ph --data-file=/path/to/your/temp_key.json`. Delete the `temp_key.json` file after successful execution."
*   **Verification:** The secret `firebase-admin-key` was confirmed to exist and have a version in Google Secret Manager.

#### 1.9 Add Firebase Authentication Admin Role to Service Account

*   **Instruction:** "Go to the [Google Cloud Console](https://console.cloud.google.com/). Ensure you have selected your `quest-ph` project. In the navigation menu, go to **IAM & Admin** > **IAM**. Find the service account with the email: `firebase-adminsdk-fbsvc@quest-ph.iam.gserviceaccount.com`. Click the pencil icon to edit its roles. Click 'Add another role' and search for **'Firebase Authentication Admin'**. Select the role and click 'Save'."
*   **Verification:** The service account was confirmed to have the "Firebase Authentication Admin" role.

#### 1.10 Register Firebase Web App

*   **Instruction:** "Go to the [Firebase Console](https://console.firebase.google.com/) and select your `quest-ph` project. Click the gear icon next to **Project Overview** to go to **Project settings**. Scroll down to the **'Your apps'** section. Click the **'Add app'** button. Select the **'Web'** icon (</>). Give your web app a nickname (e.g., 'Quest.ph Web App') and click **'Register app'**. Firebase will then display the SDK setup instructions. Please copy the entire `firebaseConfig` object (it will contain `apiKey`, `appId`, `projectId`, etc.) and paste it here. Open the file `apps/quest.ph-flutter-app/lib/firebase_options.dart` in your local project. Locate the `static const FirebaseOptions web = FirebaseOptions(...)` block. Replace the entire content of this `web` block with the `firebaseConfig` object you copied, ensuring the Dart syntax is correct (e.g., using single quotes for strings)."
*   **Verification:** The `firebase_options.dart` file was updated with the correct web app configuration.

#### 1.11 Enable Firebase Authentication (Email/Password)

*   **Instruction:** "Go to the [Firebase Console](https://console.firebase.google.com/) and select your `quest-ph` project. In the left-hand menu, click on **Authentication**. If you see a 'Get started' button, click it. Once you are on the **'Sign-in method'** tab, find **'Email/Password'** in the list. Click the pencil icon next to it and **enable it**. Make sure to save your changes."
*   **Verification:** Email/Password was confirmed to be enabled as a sign-in provider.

#### 1.12 Backend URL Update (Flutter)

*   **Action:** Update the Flutter application's backend base URL for local development.
*   **Instructions:**
    1.  Open the file `apps/quest.ph-flutter-app/lib/services/api_service.dart`.
    2.  Locate the line: `static const String baseUrl = 'https://quest.ph-backend-342229165224.asia-southeast1.run.app';`
    3.  Change it to: `static const String baseUrl = 'http://127.0.0.1:3000';`
    4.  Open the file `apps/quest.ph-flutter-app/lib/services/job_service.dart`.
    5.  Locate the line: `final String _baseUrl = 'https://quest.ph-backend-342229165224.asia-southeast1.run.app/jobs';`
    6.  Change it to: `final String _baseUrl = 'http://127.0.0.1:3000/jobs';`
    7.  Open the file `apps/quest.ph-flutter-app/lib/screens/dev_mode_screen.dart`.
    8.  Locate the line: `final url = Uri.parse('https://quest.ph-backend-342229165224.asia-southeast1.run.app/auth/custom-token');`
    9.  Change it to: `final url = Uri.parse('http://127.0.0.1:3000/auth/custom-token');`
*   **Verification:** Confirm that all three files now point to `http://127.0.0.1:3000` (or the specific path).

#### 1.13 Flutter Android Configuration Update

*   **Action:** Update the `google-services.json` file for the Android Flutter application.
*   **Instructions:**
    1.  Go to the [Firebase Console](https://console.firebase.google.com/) and select your `quest.ph` project.
    2.  Go to **Project settings** (gear icon) > **General**.
    3.  Scroll down to the **'Your apps'** section and click on your Android app (e.g., `com.example.quest.ph_app`).
    4.  Click the **`google-services.json`** button to download the file.
    5.  **Copy the entire content** of this downloaded JSON file.
    6.  Open the file `apps/quest.ph-flutter-app/android/app/google-services.json` in your local project.
    7.  **Replace the entire content** of this file with the content you copied from the newly downloaded file.
*   **Verification:** The `google-services.json` file should now contain the correct configuration for the `quest-ph` project.

#### 1.14 Flutter iOS Configuration Update (Optional for Ubuntu users)

*   **Action:** Update the `GoogleService-Info.plist` file for the iOS Flutter application.
*   **Instructions:**
    1.  Go to the [Firebase Console](https://console.firebase.google.com/) and select your `quest.ph` project.
    2.  Go to **Project settings** (gear icon) > **General**.
    3.  Scroll down to the **'Your apps'** section and click on your iOS app.
    4.  Click the **`GoogleService-Info.plist`** button to download the file.
    5.  **Copy the entire content** of this downloaded XML file.
    6.  Open the file `apps/quest.ph-flutter-app/ios/Runner/GoogleService-Info.plist` in your local project.
    7.  **Replace the entire content** of this file with the content you copied from the newly downloaded file.
*   **Verification:** The `GoogleService-Info.plist` file should now contain the correct configuration for the `quest-ph` project.

#### 1.15 Update `nx.json` Deployment Commands

*   **Action:** Update the Docker image and Cloud Run deployment commands in `nx.json` to use the new `quest-ph` project ID.
*   **Instructions:**
    1.  Open the file `nx.json` in the root of your project.
    2.  Locate the `deploy` target for `quest.ph-nestjs-api`.
    3.  Within the `commands` array, update the following lines:
        *   `"docker tag quest-ph-backend gcr.io/up2you-app/quest-ph-backend"` to `"docker tag quest-ph-backend gcr.io/quest-ph/quest-ph-backend"`
        *   `"docker push gcr.io/up2you-app/quest-ph-backend"` to `"docker push gcr.io/quest-ph/quest-ph-backend"`
        *   `"gcloud run deploy quest-ph-backend --image gcr.io/up2you-app/quest-ph-backend --platform managed --region asia-southeast1 --allow-unauthenticated"` to `"gcloud run deploy quest-ph-backend --image gcr.io/quest-ph/quest-ph-backend --platform managed --region asia-southeast1 --allow-unauthenticated"`
*   **Verification:** Confirm the `nx.json` file now uses `gcr.io/quest-ph/quest-ph-backend` for Docker image and Cloud Run deployments.

#### 1.16 Update OpenTofu Configuration

*   **Action:** Update the `project_id` in the OpenTofu configuration.
*   **Instructions:**
    1.  Open the file `apps/quest.ph-nestjs-api/opentofu/tofu.tfvars`.
    2.  Locate the line: `project_id = "up2you-app"`
    3.  Change it to: `project_id = "quest-ph"`
*   **Verification:** Confirm the `tofu.tfvars` file now uses `quest-ph` as the project ID.

#### 1.17 Activate Firebase Storage

*   **Action:** Activate the Firebase Storage service for the project. This is a one-time manual step that must be completed before the OpenTofu configuration for storage rules can be applied.
*   **Instructions:**
    1.  Go to the [Firebase Console](https://console.firebase.google.com/project/quest-ph/storage).
    2.  Click the **"Get Started"** button.
    3.  Follow the on-screen prompts. You can accept the default security rules, as they will be overwritten by our OpenTofu configuration.
    4.  Choose a location for your storage bucket (e.g., `asia-southeast1`).
*   **Verification:** The Firebase Storage service is active and accessible in the Firebase Console.

#### 1.2 Xendit Webhooks

Here's a step-by-step guide to configure the necessary webhooks in your Xendit dashboard:

  Your ngrok URL is https://a7b78471469c.ngrok-free.app/xendit/webhook. We will use this for the URL input.

  Step-by-Step Configuration:

   1. Find the "INVOICES" Section:
       * Scroll down until you find the product group title INVOICES.
       * Underneath it, you'll see a row labeled Invoices paid.
       * Action: In the input field next to Invoices paid, paste your ngrok URL:
          https://a7b78471469c.ngrok-free.app/xendit/webhook
       * Action: Click the "Test and save" button for this row.
       * (Optional but recommended): You might also want to check the "Also notify my application when an invoice has expired" checkbox. This can be useful for our dispute
         resolution later.

   2. Find the "PAYOUTS V3" Section:
       * Scroll down until you find the product group title Payouts v3.
       * Underneath it, you'll see a row labeled Payouts v3. (This likely covers succeeded, failed, and reversed events, as described in its tooltip).
       * Action: In the input field next to Payouts v3, paste your ngrok URL:
          https://a7b78471469c.ngrok-free.app/xendit/webhook
       * Action: Click the "Test and save" button for this row.

  What to Expect After "Test and save":

   * After you click "Test and save" for each, Xendit will send a test webhook to your ngrok URL.
   * Crucially, this is where you'll get your `XENDIT_CALLBACK_TOKEN`. After saving the webhook, Xendit should display or provide you with this token somewhere on the screen (often
     near the webhook URL configuration, or in a confirmation dialog). Make sure to copy it.

  Once You've Saved Both and Copied the Token:

   1. Manually Update your `.env` file:
       * Open apps/quest.ph-nestjs-api/.env.
       * Paste the copied token as the value for XENDIT_CALLBACK_TOKEN:

   1         XENDIT_SECRET_KEY=YOUR_SECRET_KEY_HERE
   2         XENDIT_CALLBACK_TOKEN=YOUR_NEWLY_COPIED_TOKEN_HERE
   2. Restart your backend:
       * In your terminal, stop the currently running backend (Ctrl+C).
       * Start it again: nx run quest.ph-nestjs-api:serve (This will pick up the new .env changes).