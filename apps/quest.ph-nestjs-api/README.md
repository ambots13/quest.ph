# quest.ph-nestjs-api

This project was generated using [Nx](https://nx.dev).

## Development server

Run `nx serve quest.ph-nestjs-api` for a dev server. Navigate to http://localhost:3000/. The application will automatically reload if you change any of the source files.

## Build

Run `nx build quest.ph-nestjs-api` to build the project. The build artifacts will be stored in the `dist/` directory.

## Running unit tests

Run `nx test quest.ph-nestjs-api` to execute the unit tests via [Jest](https://jestjs.io).

## Running end-to-end tests

Run `nx e2e quest.ph-nestjs-api-e2e` to execute the end-to-end tests via [Jest](https://jestjs.io).

For more information please visit the [Nx Documentation](https://nx.dev/nestjs).

## Cloud Function Deployment & Comprehensive IAM Setup

Deploying 2nd Generation Firebase Cloud Functions (especially with Eventarc triggers) requires a comprehensive set of IAM permissions for various principals involved in the deployment and runtime.

**Problem Encountered:**
Initial deployment attempts failed with "Permission denied while using the Eventarc Service Agent" and "Error generating the service identity for pubsub.googleapis.com." This indicated missing permissions for Google-managed service accounts.

**Required IAM Roles and Principals (for Deployment & Runtime):**

To ensure successful deployment and execution of 2nd Generation Cloud Functions, the following principals need specific roles.

1.  **Your Deploying Google Account (e.g., `sogekingu1@gmail.com`):**
    *   **Role:** `Owner` (This comprehensive role typically covers all necessary permissions for deployment, API enablement, and service account management.)
    *   **Additional Role (Troubleshooting):** `Service Account User` (on the `quest-ph@appspot.gserviceaccount.com` service account). This ensures your account can act on behalf of the App Engine default service account during deployment.

2.  **App Engine Default Service Account (e.g., `quest-ph@appspot.gserviceaccount.com`):**
    *   **Role:** `Editor` (This is a broad role often granted by default.)
    *   **Additional Roles (for Function Runtime & Integration):**
        *   `Cloud Functions Admin`
        *   `Service Account User`
        *   `Pub/Sub Admin` (or `Pub/Sub Editor`)
        *   `Eventarc Admin`

3.  **Eventarc Service Agent (e.g., `service-<YOUR_PROJECT_NUMBER>@gcp-sa-eventarc.iam.gserviceaccount.com`):**
    *   This is a Google-managed service account implicitly created when Eventarc is first used.
    *   **Role:** `Eventarc Service Agent`

**Automation Status & Manual Prerequisites:**

*   **Eventarc Service Agent Role Grant:** **Automated via OpenTofu.** The `roles/eventarc.serviceAgent` role for the Eventarc Service Agent is now managed by the OpenTofu configuration in `opentofu/google_cloud.tf`.
*   **OpenTofu State Bucket Creation:** **Manual Prerequisite.** The GCS bucket (`quest-ph-tf-state`) used by OpenTofu for state management must be created manually *before* running `tofu init`.
    ```bash
    gcloud storage buckets create gs://quest-ph-tf-state --project=quest-ph --location=<YOUR_REGION>
    ```
    *Replace `<YOUR_REGION>` with your desired Google Cloud region (e.g., `asia-southeast1`).*
*   **Other IAM Roles:** The roles for your deploying Google Account and the App Engine Default Service Account are typically managed outside of this specific OpenTofu configuration.

**Note on Further Automation:**
All IAM role grants for Google-managed service accounts *can* be integrated into the OpenTofu configuration (`opentofu/google_cloud.tf` or similar) to ensure automated, consistent, and secure setup for future deployments and new projects. This manual documentation serves as a reference for the current automation status and remaining manual steps.

## Features Implemented

- **Work Experience API:** CRUD endpoints for managing user work experiences (`/profiles/experience`).
- **Portfolio API:** CRUD endpoints for managing user portfolio items (`/profiles/portfolio`), including signed URL generation for image uploads.
- **Escrow Payment System (Xendit Integration):**
    - **Invoices:** Secure creation of Xendit Invoices for job funding (`/payments/fund`).
    - **Payouts:** Secure creation of Xendit Payouts for releasing funds to freelancers (`/payments/release`).
    - **Webhooks:** Secure handling of Xendit webhooks (`invoice.paid`, `payout.succeeded`, `payout.failed`) with `x-callback-token` verification.
    - **Payment Details:** Secure storage of freelancer bank details (`/profiles/payment-details`) in a private subcollection.
