# quest.ph

This project, named quest.ph, is a Flutter application with a NestJS backend, designed as a platform for connecting freelancers and clients.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Firebase and Google Sign-In Setup

### 1. Enable APIs and Auth Providers

1.  **Enable People API:** This is required to fetch user profile information.
    ```bash
    gcloud services enable people.googleapis.com --project=YOUR_PROJECT_ID
    ```
2.  **Enable Google Sign-In Provider in Firebase:**
    - Go to the [Firebase Console](https://console.firebase.google.com/) and select your project.
    - Navigate to **Authentication** > **Sign-in method** tab.
    - Click **Add new provider** and select **Google**.
    - **Enable** the provider and ensure your Web Client ID is selected.
    - Click **Save**.

### 2. Android Configuration

1.  **Generate SHA-1 Fingerprint:**
    - Run the following command in your terminal to get the debug SHA-1 key:
      ```bash
      keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android
      ```
2.  **Add SHA-1 to Firebase:**
    - In the Firebase Console, go to **Project settings** > **General** tab.
    - Select your Android app, click **Add fingerprint**, and paste the SHA-1 key.
3.  **Update `google-services.json`:**
    - Download the new `google-services.json` file from the same page.
    - Replace the existing file at `apps/quest.ph-flutter-app/android/app/google-services.json`.

### 3. Web Configuration

1.  **Create OAuth Client ID:**
    - Go to the [Google Cloud Console Credentials Page](https://console.cloud.google.com/apis/credentials).
    - Click `+ CREATE CREDENTIALS` > `OAuth client ID`.
    - Set **Application type** to `Web application`.
    - Add `http://localhost` (and any local ports) to **Authorized JavaScript origins**.
    - Add your deployed URL (e.g., `https://quest-ph.web.app`) to **Authorized JavaScript origins**.
    - Add `https://quest-ph.firebaseapp.com/__/auth/handler` to **Authorized redirect URIs**.
2.  **Add Client ID to `index.html`:**
    - Create the credential and copy the **Client ID**.
    - Open `apps/quest.ph-flutter-app/web/index.html`.
    - Add the following `<meta>` tag inside the `<head>` section, replacing the content with your Client ID:
      ```html
            <meta name="google-signin-client_id" content="YOUR_WEB_CLIENT_ID.apps.googleusercontent.com">
            ```
      
      ## Features Implemented
      
      - **Work Experience Management:** Users can add, edit, delete, and view their work experience on their profile.
- **Portfolio Management:** Users can add, edit, delete, and view their portfolio items (with images and links) on their profile.
- **Escrow Payment UI:**
    - **Client Funding:** "Fund Job" button on job details initiates Xendit invoice payment.
    - **Real-time Status:** Job status updates instantly to "Funded" upon payment confirmation via webhooks.
    - **Fund Release:** "Approve & Release Funds" button for clients to disburse payment to freelancers upon job completion.
    - **Payment Settings:** Freelancers can securely save their bank details for payouts via the "Payment Methods" screen in their profile.
      