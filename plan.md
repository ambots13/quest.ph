### quest.ph MVP Implementation Guide

**Goal:** A functional mobile and web application with user authentication and a basic "todos" list, leveraging your chosen tech stack.

**Tech Stack Recap:**
*   **Mobile Frontend:** Flutter
*   **Web Frontend:** Flutter (hosted on Firebase Hosting)
*   **Backend API:** NestJS on Google Cloud Run
*   **Database:** Cloud Firestore
*   **Authentication:** Firebase Authentication
*   **User Media Storage:** Google Cloud Storage (for future features)

---\n**Important Considerations for MVP & Beyond:**

*   **Security Rules:** Crucial for Cloud Firestore. Define rules to control who can read/write data (e.g., only authenticated users, only the owner of a todo).
*   **Environment Variables:** Manage API keys and sensitive information securely (e.g., using Google Cloud Secret Manager for NestJS, and Flutter's build configurations).
*   **Error Handling:** Implement robust error handling and user feedback in both frontend and backend.
*   **IaC for Google Cloud:** For production, transition manual Cloud Run deployments to IaC using Google Cloud Build/Deploy or Terraform.
*   **Media Uploads:** Once the core MVP is stable, research on how to tackle this with cost optimized best practices.

---\n#### Phase 1: Cloud Project Setup [x] Done

1.  **Create Google Cloud Project:**
    *   Go to the [Google Cloud Console](https://console.cloud.google.com/).
    *   Create a new project (e.g., `quest.ph-app`).
    *   Note down your Project ID.
2.  **Enable Google Cloud APIs:**
    *   **Ensure `gcloud CLI` is installed and authenticated:** If not, follow the official Google Cloud SDK installation guide.
    *   Open your terminal and run the following command to enable all necessary APIs for your project:
        ```bash
        gcloud services enable \
            run.googleapis.com \
            firestore.googleapis.com \
            identitytoolkit.googleapis.com \
            cloudbuild.googleapis.com \
            artifactregistry.googleapis.com \
            storage.googleapis.com \
            --project=quest.ph-app
        ```
3.  **Create Google Cloud Storage Bucket for OpenTofu State (Manual Step):**
    *   This bucket is required to store OpenTofu's state file and must be created manually before running `tofu init`.
    *   Open your terminal and use the `gcloud CLI`:
        ```bash
        gcloud storage buckets create gs://quest.ph-tf-state --project=<YOUR_PROJECT_ID> --location=<YOUR_REGION>
        ```
        *   Replace `<YOUR_PROJECT_ID>` with your actual Google Cloud Project ID.
        *   Replace `<YOUR_REGION>` with your desired Google Cloud region (e.g., `asia-southeast1`).
4.  **Create Firebase Project:**
    *   Go to the [Firebase Console](https://console.firebase.google.com/).
    *   Click "Add project" and select your newly created Google Cloud Project.
    *   Follow the steps to create the Firebase project.
    *   **Enable Firebase Authentication:** In the Firebase Console, go to "Authentication" > "Sign-in method" and enable "Email/Password" and any social providers (e.g., Google) you plan to use.
    *   **Enable Cloud Firestore:** In the Firebase Console, go to "Firestore Database" and click "Create database". Start in "production mode" and set up security rules later.
    *   **Set up Firebase Hosting:** In the Firebase Console, go to "Hosting" and follow the initial setup steps.

---\n#### Phase 2: Backend (NestJS on Google Cloud Run) [x] Done

1.  **Initialize NestJS Project:**
    *   Ensure Node.js and npm/yarn are installed.
    *   Install NestJS CLI: `npm i -g @nestjs/cli`
    *   Create a new project: `nest new quest.ph-backend`
    *   `cd quest.ph-backend`
2.  **Install Firebase Admin SDK:**
    *   `npm install firebase-admin`
3.  **Configure Firebase Admin SDK:**
    *   In your Google Cloud Project, go to "IAM & Admin" > "Service Accounts".
    *   Create a new service account. Grant it roles like `Cloud Datastore User` (for Firestore access) and `Firebase Authentication Admin`.
    *   Generate a new JSON key for this service account and save it securely (e.g., `firebase-admin-key.json`).
    *   In your NestJS app, load this key to initialize the Firebase Admin SDK.
4.  **Implement Authentication Endpoints:**
    *   Create NestJS controllers/services for user registration and login.
    *   Use `firebase-admin` to create users (for registration) and verify ID tokens (for login).
    *   Example: `AuthService.ts` to interact with `firebase-admin.auth()`.
5.  **Implement Todos API:**
    *   Generate a todos module: `nest g module todos`
    *   Generate a todos controller and service: `nest g controller todos` `nest g service todos`
    *   In `TodosService.ts`, use `firebase-admin.firestore()` to implement CRUD operations for a `todos` collection.
        *   **Dummy Data:** For now, you can manually add some dummy todo items directly in the Cloud Firestore console (e.g., `todos` collection, documents like `{ title: "Buy groceries", completed: false }`).
6.  **Containerize NestJS Application:**
    *   Create a `Dockerfile` in your `quest.ph-backend` root:
        ```dockerfile
        # Use a Node.js base image
        FROM node:18-alpine

                                # Set working directory
        WORKDIR /app

                                # Copy package.json and package-lock.json
        COPY package*.json ./

                                # Install dependencies
        RUN npm install

                                # Copy source code
        COPY . .

                                # Build the NestJS application
        RUN npm run build

                                # Expose the port your NestJS app listens on (default 3000)
        EXPOSE 3000

                                # Start the application
        CMD [ "node", "dist/main" ]
        ```
7.  **Deploy to Google Cloud Run:**
    *   Ensure `gcloud CLI` is installed and configured for your project.
    *   Build and push Docker image to Artifact Registry:
        `gcloud builds submit --tag gcr.io/<YOUR_PROJECT_ID>/quest.ph-backend`
    *   Deploy to Cloud Run:
        `gcloud run deploy quest.ph-backend --image gcr.io/<YOUR_PROJECT_ID>/quest.ph-backend --platform managed --region <YOUR_REGION> --allow-unauthenticated`
        *   Replace `<YOUR_PROJECT_ID>` and `<YOUR_REGION>` (e.g., `asia-southeast1`).
        *   `--allow-unauthenticated` is for initial testing; you'll secure it later.
    *   Note the service URL provided by Cloud Run.

---\n#### Phase 3: Mobile Frontend (Flutter) [x] Done

1.  **Initialize Flutter Project:**
    *   Ensure Flutter SDK is installed.
    *   Create a new project: `flutter create quest.ph`
    *   `cd quest.ph`
2.  **Add Firebase Dependencies:**
    *   In `pubspec.yaml`, add:
        ```yaml
        dependencies:
          flutter:
            sdk: flutter
          firebase_core: ^2.x.x
          firebase_auth: ^4.x.x
          cloud_firestore: ^4.x.x
          # For HTTP requests to your NestJS backend
          http: ^1.x.x
        ```
    *   Run `flutter pub get`.
3.  **Configure Firebase for Flutter:**
    *   Follow the official Firebase documentation to add your Flutter app to your Firebase project (Android, iOS, Web). This involves downloading `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) and placing them correctly.
    *   Initialize Firebase in `main.dart`:
        ```dart
        import 'package:firebase_core/firebase_core.dart';
        import 'package:flutter/material.dart';
        import 'firebase_options.dart'; // Auto-generated by FlutterFire CLI

        void main() async {
          WidgetsFlutterBinding.ensureInitialized();
          await Firebase.initializeApp(
            options: DefaultFirebaseOptions.currentPlatform,
          );
          runApp(MyApp());
        }
        ```
4.  **Implement Authentication UI & Logic:** [x] Done
    *   Design your authentication page (`auth_page.dart`) based on your specs.
    *   Use `firebase_auth` to handle user registration (`FirebaseAuth.instance.createUserWithEmailAndPassword`) and login (`FirebaseAuth.instance.signInWithEmailAndPassword`).
    *   Navigate users to the Todos page upon successful authentication.
    *   **Notes:** Implemented email verification for user registration. Users are now redirected to a verification screen if their email is not verified. Resend verification email and logout options are available on the verification screen.
5.  **Implement Todos UI & Logic:** [x] Done
    *   Create a `todos_page.dart`.
    *   Use `cloud_firestore` to:
        *   Display todos: `FirebaseFirestore.instance.collection('todos').snapshots()` (for real-time updates).
        *   Add new todos: `FirebaseFirestore.instance.collection('todos').add(...)`.
        *   Mark as complete: `FirebaseFirestore.instance.collection('todos').doc(todoId).update(...)`.
    *   For this MVP, you can directly interact with Firestore from Flutter.

---\n#### Phase 4: Web Frontend (Flutter Web) [x] Done

1.  **Enable Flutter Web Support:** [x] Done
    *   In your `quest.ph` directory: `flutter config --enable-web`
    *   `flutter create .` (to generate web files for an existing project)
2.  **Build for Web:** [x] Done
    *   `flutter build web` (output in `build/web`)
3.  **Deploy to Firebase Hosting:** [x] Done
    *   Ensure `firebase-tools` CLI is installed: `npm install -g firebase-tools`
    *   Log in: `firebase login`
    *   Initialize Hosting in your Flutter project root: `firebase init hosting`
        *   **Prompts:**
            *   `Are you ready to proceed? (Y/n)` -> Answer `Y`
            *   `What do you want to use as your public directory? (public)` -> Enter `build/web`
            *   `Configure as a single-page app (rewrite all URLs to /index.html)? (y/N)` -> Answer `y`
            *   `Set up automatic builds and deploys with GitHub? (Y/n)` -> Answer `n` (since you use GitLab)
            *   `File build/web/index.html already exists. Overwrite? (y/N)` -> Answer `y`
        *   Select your Firebase project.
        *   Set public directory to `build/web`.
        *   Configure as a single-page app (rewrite all URLs to `/index.html`).
    *   Deploy: `firebase deploy --only hosting`
    *   Note the Hosting URL (your free `web.app` subdomain).

---\n#### Phase 5: Initial Data & Testing [x] Done

1.  **Populate Dummy Data:** [x] Done
    *   Go to your [Firebase Console](https://console.firebase.google.com/) > "Firestore Database".
    *   Manually create a collection named `todos`.
    *   Add a few documents, each with fields like `title` (string) and `completed` (boolean).
2.  **Test Authentication:**
    *   Run your Flutter mobile app on an emulator/device.
    *   Test user registration and login.
    *   Run your Flutter web app in a browser (using the Firebase Hosting URL).
    *   Test user registration and login.
3.  **Test Todos:**
    *   From both mobile and web apps, verify that the dummy todos are displayed.
    *   Test adding new todos and marking them as complete.

---\n#### Phase 6: Core Feature Development

1.  **Resolve Web Hosting Display Issue:** [x] Done
    *   Investigate why `quest.ph-app.web.app` is showing a blank page despite successful deployment.
    *   Possible causes: JavaScript errors, incorrect base href, caching issues, or missing assets.
2.  **Implement Missing Backend Functionality on Frontend:**
    *   **Chatting:** [x] Done
        *   **Data Model (Firestore):**
            *   `users`: Stores user information.
            *   `chats`: Top-level collection for chat threads, with `participants`, `lastMessage`, and `lastMessageTimestamp`.
            *   `messages`: Subcollection within each chat document for individual messages, with `senderId`, `text`, and `timestamp`.
        *   **Security Rules (firestore.rules):**
            *   Users can only read/write their own user document.
            *   Users can only read/create/update a chat if they are a participant.
            *   Users can only read messages in a chat they are a participant of.
            *   Users can only create a message if they are a participant and the `senderId` is their own.
            *   Updating/deleting messages is disallowed.
        *   **Testing Strategy & "Dev Mode":**
            *   A `devMode` flag in the Flutter app will enable a simplified login screen to bypass authentication by specifying a `uid`.
            *   In "dev mode", the chat screen will allow simulating both users in a conversation for testing.
    *   **Creating Jobs:** [x] Done
        *   **Core UI/Backend (Job Posting & Listing for Client):** [x] Done
        *   **Clients can view their created jobs in the manage section:** [x] Done
        *   **Clients can view the details of their created jobs:** [x] Done
            *   When a client views their own job, they will see an "Edit" button and a section for applicants, instead of the "Apply Now" button.
    *   **Apply for Jobs:** [x] Done
        *   **Freelancer Flow:** Modified `JobCard` to navigate to `JobDetailsScreen` when tapped, allowing freelancers to view full job details before applying. The actual application is handled on `JobDetailsScreen`.
        *   **Bug Fix:** Resolved the bug where applicant count displayed on `JobDetailsScreen` was 0 for non-owners, even when `applicantCount` in Firestore was > 0, by implementing a Cloud Function and UI updates.
        *   **Cloud Function for Applicant Count:** Implemented a Firebase Cloud Function to automatically increment `applicantCount` on job documents when a new applicant is created.
        *   **UI/UX Enhancements:** Fixed infinite loading spinner, ensured UI counter updates after application, and implemented navigation to `MyApplicationsScreen` post-application.
        *   **Sorted Application List:** Refactored the data model to use a top-level `applications` collection, allowing for proper sorting of a freelancer's applied jobs by application date. This involved updating the `JobService`, the backend Cloud Function, and the Firestore security rules.
    *   **View Projects (Freelancer):** [x] Done
    *   **View Applicants (Client):** [x] Done
        *   When a client views their own job details, they will see a list of applicants.
        *   Clients can click on an applicant to view their profile.
        *   Clients can initiate a direct message with an applicant from the applicant list.
    *   **Edit Job (Client):** [x] Done
        *   Clients will have an "Edit" button on their job details page to modify the job posting.
    *   **Creating Profiles:** [x] Done
        *   **Profile Setup Screen:** Implemented a mandatory profile setup screen for new users to enter their display name, tagline, skills, and select their role (Client or Freelancer).
        *   **Edit Profile Screen:** Users can edit their profile information from the profile screen.
    *   **Displaying Jobs/Freelancers:** [x] Done
    *   **Searching:** [x] Done
        *   Implemented search functionality to query job and freelancer data from the backend.
        *   Filters are now dynamically fetched from the backend.
        *   The default search category is now based on the user's role.
        *   The job category is now displayed in the job details screen and job card.
    *   **Implement Social Logins (Google [x], Facebook, Apple):** Integrate authentication via social providers.
3.  **Add Application Logo:** [x] Done
    *   Design or integrate a suitable logo for the application.
    *   Update splash screens, app icons, and web favicons.

#### Phase 7: Security & Hardening [x] Done

1.  **Implement Robust Security Rules:** [x] Done
    *   Defined and enforced granular security rules for Cloud Firestore to protect data.
    *   Secured backend API endpoints with proper authentication and authorization.
    *   **IAM Automation:** Automated Eventarc Service Agent role grant via OpenTofu for Cloud Functions.
    *   **Deployment Security:** Removed redundant `--set-secrets` flag from `nx.json` to ensure secure secret management via Google Cloud Secret Manager.
    *   **Firestore Indexing:** Defined a composite index for the `applications` collection in OpenTofu to support sorted queries.
2.  **Environment Variable Management:**
    *   Implement secure handling of API keys and sensitive information.
3.  **Error Handling & Logging:**
    *   Enhance error handling and logging across the application for better debugging and monitoring.

#### Phase 8: Profile Enhancement [x] Done

1.  **Profile Picture Uploads:** [x] Done
    *   Allow users to upload and change their profile picture.
    *   Integrate with Google Cloud Storage for secure image storage.
2.  **Portfolio & Experience:** [x] Done
    *   Add sections for users to list their work experience, education, and portfolio.
        *   **Sub-Task: Work Experience** [x] Done
            *   **Backend (NestJS):**
                *   **Data Model:** Update the `user_profiles` collection in Firestore. Each user document will have a new subcollection named `experience`.
                *   Each document in the `experience` subcollection will represent one work experience entry and contain: `title` (string), `company` (string), `location` (string), `startDate` (timestamp), `endDate` (timestamp, nullable), `description` (string).
                *   **API Endpoints:** Create a new `experience` module (`nest g module experience`, etc.).
                    *   `POST /profiles/experience`: Creates a new work experience document in the user's `experience` subcollection.
                    *   `PUT /profiles/experience/:id`: Updates a specific work experience document.
                    *   `DELETE /profiles/experience/:id`: Deletes a specific work experience document.
            *   **Frontend (Flutter):**
                *   **Data Model:** Create a `work_experience.dart` model file.
                *   **Service:** Add `addExperience`, `updateExperience`, `deleteExperience` methods to `user_profile_service.dart`.
                *   **UI:**
                    *   On the `ProfileScreen`, display a list of the user's work experiences.
                    *   Add an "Add" button to navigate to a new `AddEditExperienceScreen`.
                    *   Tapping an existing experience item will also navigate to `AddEditExperienceScreen`, pre-filled with the data for editing.
    
3.  **UI/UX Polish:** [x] Done
    *   Improve the overall layout and design of the profile screen to be more visually appealing and professional.
    *   **Enhance Education Section:** [x] Done. Updated the Education UI to match the cleaner, more detailed look of the Work Experience section.
    *   **Improve Portfolio Cards:** [x] Done. Upgraded the visual design of portfolio items.
    *   **Better Empty States:** [x] Done. Added friendly, descriptive messages (and icons) when sections like Experience or Portfolio are empty.
    *   **Refine Loading States:** [x] Done. Improved the loading indicators for a smoother feel.

#### Phase 9: Secured Escrow Payment System (Xendit) [x] Done

**Goal:** Implement a secure, fraud-resistant escrow system enabling clients to fund projects and the platform to release funds to freelancers.

1.  **Xendit Account Setup (Manual):** [x] Done
    *   Sign up for a [Xendit Account](https://dashboard.xendit.co/register).
    *   **API Keys:** Generate a Secret API Key with "Money-In" and "Money-Out" permissions.
    *   **Webhooks:** Configure the Webhook URL (e.g., `https://<YOUR_API_URL>/xendit/webhook`) for:
        *   `Invoice Paid`
        *   `Payout Succeeded`
        *   `Payout Failed`
    *   **Verification:** Note down the **Callback Verification Token** for webhook security.

2.  **Backend (NestJS) Security & Logic:** [x] Done
    *   **Install SDK:** `npm install xendit-node`.
    *   **Secrets Management:** Store Xendit API Keys and Callback Token in Google Secret Manager. DO NOT hardcode.
    *   **Create Module:** `nest g module xendit`.
    *   **Implement Funding (Invoice):**
        *   **Validation:** Endpoint `POST /payments/fund` must fetch the job from Firestore and use the *stored* `budget` for the invoice amount. Verify `request.user.uid === job.clientId`.
        *   **Integration:** Call Xendit to create an invoice.
    *   **Implement Disbursement (Payout):**
        *   **Validation:** Endpoint `POST /payments/release` must verify ownership (`clientId`).
        *   **Destination:** Fetch the freelancer's *saved* bank details from their user profile. Do not accept bank details in the release request.
        *   **Integration:** Call Xendit Payout API.
    *   **Secure Webhook Handler:**
        *   **Guard:** Implement a Guard to verify the `x-callback-token` header against your secret.
        *   **Idempotency:** Before updating status, check if the job is already in the target state (`funded` or `paid_out`).
        *   **Transactions:** Use Firestore Transactions to update job status to prevent race conditions.

3.  **Frontend (Flutter) Integration:** [x] Done
    *   **Freelancer Payment Settings:**
        *   Create a "Payment Methods" screen in User Profile.
        *   Allow freelancers to save their Bank Code and Account Number.
        *   Validate these details against Xendit's list of supported banks if possible.
    *   **Client Payment UI:**
        *   "Fund Job" button (calls `POST /payments/fund`).
        *   "Release Funds" button (calls `POST /payments/release`).
    *   **Dispute/Support UI:**
        *   Add a "Report Issue" button for stuck jobs, triggering the MAD protocol.

4.  **Database:** [x] Done
    *   **Schema Update:**
        *   `jobs`: `paymentStatus` (enum), `invoiceId`, `payoutId`, `paymentDestination`, `disputeStatus` (none/negotiating/arbitration), `negotiationExpiry` (timestamp).
        *   `users`: `paymentDetails`, `reputationScore`, `disputeCount`.
        *   `negotiations`: Collection to store offer history and evidence snapshots.

5.  **Testing Strategy:** [x] Done
    *   **Unit Tests:** Verify `XenditService` methods (mocking external API calls) and `WebhookGuard` logic (rejecting invalid tokens).
    *   **Integration (Dev Mode):** Use Xendit **Test Mode** keys. Perform a full cycle: Fund -> Webhook -> Release -> Payout Webhook. Verify Firestore updates.
    *   **Webhook Simulation:** Use `curl` or Postman to send fake events to `localhost:3000/xendit/webhook` to test idempotency and security.

#### Phase 9.5: Gamified Dispute Resolution (The "MAD" Protocol) [x] Done

**Goal:** Implement a gamified dispute resolution system using the "MAD" protocol to incentivize self-settlement and minimize administrative intervention.

**Data Model Updates (Firestore):**

*   **`jobs` Collection:**
    *   `disputeStatus`: (enum: `none`, `triggered`, `negotiating`, `arbitration`, `resolved`)
    *   `disputeTriggeredBy`: (string: `userId` of the user who triggered the dispute)
    *   `disputeTriggeredAt`: (timestamp)
    *   `negotiationExpiry`: (timestamp, 72-hour timer for negotiation phase)
    *   `lastOffer`: (object: `{ amount: number, madeBy: string, timestamp: timestamp }`, stores the last offer made)
    *   `adminFeePercentage`: (number, e.g., 0.4 for 40%) - This will be a constant, but good to note.
*   **New `disputes` Collection:**
    *   `jobId`: (string, reference to the job)
    *   `clientId`: (string, reference to the client)
    *   `freelancerId`: (string, reference to the freelancer)
    *   `status`: (enum: `triggered`, `negotiating`, `arbitration`, `resolved`)
    *   `triggeredBy`: (string, `userId`)
    *   `triggeredAt`: (timestamp)
    *   `negotiationExpiry`: (timestamp)
    *   `offers`: (array of objects: `{ amount: number, madeBy: string, timestamp: timestamp }`, chronological list of offers)
    *   `resolution`: (object: `{ type: enum('negotiated', 'arbitrated', 'auto-forfeit'), outcome: object }`)
    *   `adminNotes`: (string, for arbitration phase)

**Backend (NestJS) Implementation:**

1.  **Dispute Module (`disputes`):**
    *   `nest g module disputes`
    *   `nest g service disputes`
    *   `nest g controller disputes`

2.  **Trigger Dispute (`POST /disputes/trigger`):**
    *   **Input:** `jobId`
    *   **Logic:**
        *   Validate: User initiating the dispute must be either the client or freelancer of the job.
        *   Update `jobs` collection: Set `disputeStatus` to `triggered`, `disputeTriggeredBy`, `disputeTriggeredAt`, `negotiationExpiry` (current time + 72 hours).
        *   Create new document in `disputes` collection with initial status, `jobId`, `clientId`, `freelancerId`, `triggeredBy`, `triggeredAt`, `negotiationExpiry`.
        *   Lock funds: This implies updating the `jobs` payment status such that funds cannot be released until the dispute is resolved. (Might require an additional field in `jobs` like `fundsLocked: boolean`).

3.  **Negotiation Offers (`POST /disputes/:disputeId/offer`):**
    *   **Input:** `disputeId`, `amount` (percentage of original job budget), `message` (optional)
    *   **Logic:**
        *   Validate: User making the offer must be a participant in the dispute and it must be within the negotiation period.
        *   Update `disputes` collection: Add the new offer to the `offers` array. Update `lastOffer` in the `jobs` collection.
        *   Notify the other party of the offer.

4.  **Accept Offer (`POST /disputes/:disputeId/accept`):**
    *   **Input:** `disputeId`
    *   **Logic:**
        *   Validate: User accepting must be the non-offering party.
        *   Update `disputes` collection: Set `status` to `resolved`, record `resolution` type `negotiated`.
        *   Update `jobs` collection: Set `disputeStatus` to `resolved`. Trigger payment distribution based on the accepted offer amount.
        *   Unlock funds and perform payout (potentially reusing Xendit logic).

5.  **Scheduled Task (Cloud Scheduler + Cloud Function): Auto-Forfeit:**
    *   **Trigger:** Every N hours (e.g., 6 hours), a Cloud Function is triggered.
    *   **Logic (Cloud Function):**
        *   Query `disputes` collection for documents where `status` is `negotiating` and `negotiationExpiry` is in the past.
        *   For each expired dispute:
            *   Determine the "ghost" party (the one who didn't respond or failed to negotiate).
            *   Set `disputes.status` to `resolved` and `resolution.type` to `auto-forfeit`.
            *   Set `jobs.disputeStatus` to `resolved`.
            *   Distribute funds: Award 100% of the original budget to the non-ghost party. (This is a strong incentive for responsiveness).

6.  **Request Admin Verdict (`POST /disputes/:disputeId/request-arbitration`):**
    *   **Input:** `disputeId`
    *   **Logic:**
        *   Validate: Must be called after negotiation expiry or by either party if no resolution.
        *   Update `disputes` collection: Set `status` to `arbitration`.
        *   Update `jobs` collection: Set `disputeStatus` to `arbitration`.
        *   Notify administrators (e.g., send an email or add to an admin queue).

**Frontend (Flutter) Implementation:**

1.  **Dispute Button:**
    *   On `JobDetailsScreen` (client/freelancer view), add a "Raise Dispute" button if the job is funded and not yet completed/disputed.
    *   Confirmation dialog before triggering.

2.  **Dispute UI on `JobDetailsScreen`:**
    *   If `disputeStatus` is `triggered` or `negotiating`:
        *   Display a "Dispute in Progress" banner.
        *   Show negotiation timer.
        *   Display last offer made and by whom.
        *   UI for making/accepting offers.
    *   If `disputeStatus` is `arbitration`:
        *   "Dispute Under Review by Admin" message.
        *   "Request Admin Verdict" button (if negotiation expired and not yet requested).

3.  **Chat Integration:**
    *   Potentially add dispute-specific messages to the chat (e.g., "Dispute triggered," "Offer made," "Offer accepted").
    *   UI to facilitate evidence sharing within the chat (future consideration for "Chat Media Support").

4.  **Admin Dashboard (Simple Web UI for now):**
    *   A simple page (could be within the existing Flutter web app, or a separate internal tool).
    *   List all jobs with `disputeStatus: arbitration`.
    *   For each disputed job:
        *   Display `jobId`, `clientId`, `freelancerId`, `disputeTriggeredAt`.
        *   Link to view job details and associated chat (for evidence).
        *   Buttons for "Client Wins," "Freelancer Wins," "Split Funds (Custom)".
        *   Input for `adminNotes`.
    *   **Admin Verdict Logic:**
        *   When an admin makes a verdict:
            *   Update `disputes.status` to `resolved`, `resolution.type` to `arbitrated`, record admin notes.
            *   Update `jobs.disputeStatus` to `resolved`.
            *   Calculate payout: `budget * (1 - adminFeePercentage)` to the winner.
            *   Trigger payout.

**Security Rules (Firestore):**

*   **`disputes` Collection:**
    *   `read`: Only `clientId` and `freelancerId` of the associated job.
    *   `create`: Only `clientId` or `freelancerId` if `jobs.disputeStatus` is `none`.
    *   `update`: Only `clientId` or `freelancerId` for making/accepting offers during `negotiating` phase. Admin can update during `arbitration`.
*   **`jobs` Collection:**
    *   Modify `update` rules to prevent `paymentStatus` changes when `disputeStatus` is not `none` or `resolved`.
    *   Allow `disputeStatus` updates only by authorized dispute participants or admin.

**Testing Strategy:**

*   **Unit Tests (NestJS):** Test `DisputeService` methods, ensuring validation, data updates, and fund locking/unlocking logic. Mock Firestore interactions.
*   **Integration Tests (NestJS):** Test API endpoints (`/trigger`, `/offer`, `/accept`, `/request-arbitration`) with simulated user authentication and job data.
*   **Manual End-to-End (Flutter + NestJS):**
    *   **Scenario 1: Successful Negotiation:** Client triggers dispute -> Freelancer makes offer -> Client accepts -> Funds released.
    *   **Scenario 2: Auto-Forfeit:** Client triggers dispute -> Freelancer is non-responsive for 72+ hours -> Scheduled task runs -> Funds auto-forfeit to client.
    *   **Scenario 3: Arbitration:** Client triggers dispute -> Negotiation fails -> Either party requests admin verdict -> Admin intervenes -> Funds distributed.
*   **Cloud Function Testing:** Simulate Pub/Sub triggers for the auto-forfeit Cloud Function.

#### Phase 10: Deployment Automation & Optimization

1.  **Create Mobile Deployment Script:** [x] Done
    *   Created a `deploy.sh` script to build and deploy the Android and iOS apps to Firebase App Distribution.
2.  **Performance Optimization:**
    *   Optimize Flutter app performance (e.g., image loading, widget rebuilding).
    *   Optimize NestJS backend performance and cold start times on Cloud Run.
3.  **Scalability Review:**
    *   Review and optimize the. application for scalability under increased load.
4.  **Add Nx Commands for IaC:** [x] Done
    *   Added `deploy-rules`, `tofu-init`, and `tofu-apply` commands to `nx.json` to streamline Firestore and OpenTofu deployments.

---\n#### Phase 11: Web UI/UX Enhancements

1.  **Responsive Design & Layout Adjustments:**
    *   Adapt the web application's UI to be more visually appealing and functional on larger screens (desktops, tablets).
    *   Implement responsive layouts that utilize available screen real estate effectively.

---
**Future Considerations (Beyond MVP):**

*   **Media Uploads:** Integrate cloud storage for user media uploads (e.g., images, videos).
*   **Chat Media Support:** Enable sending images/files in chat to serve as better evidence for disputes.
*   **Advanced Search & Filtering:** Implement more sophisticated search capabilities.
*   **Notifications:** Develop in-app and push notification systems.
*   **Payment Integration:** Integrate payment gateways for transactions.
*   **User Reviews & Ratings:** Implement a system for users to review and rate each other.