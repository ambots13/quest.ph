# Required Environment Variables and Configuration

This project requires the following sensitive keys to be configured for deployment and local development. 
**NEVER commit the actual values of these keys to source control.**

### 1. Xendit API Configuration (Backend)
- **Key Name:** `XENDIT_SECRET_KEY`
- **Usage:** Used by the NestJS backend (`apps/quest.ph-nestjs-api/`) for authenticating with the Xendit API.
- **Setup:** Add this to your production environment (e.g., Google Cloud Secret Manager) and configure your runtime environment to inject it.

### 2. Firebase/Google Configuration (Frontend)
These keys are required in `apps/quest.ph-flutter-app/ios/Runner/GoogleService-Info.plist`. 
Do **not** commit the file containing these real values to Git.

- **`API_KEY`**: Required for Firebase initialization.
- **`GCM_SENDER_ID`**: Required for Cloud Messaging.
- **`GOOGLE_APP_ID`**: Required for Firebase application identification.

### Instructions
1.  For local development, copy the `.example` template files (e.g., `apps/quest.ph-nestjs-api/.env.example` to `.env`) and fill in the values locally.
2.  Ensure these files are ignored by git (they are already added to `.gitignore`).
3.  For production, use a secure secret management service to inject these values at runtime.
