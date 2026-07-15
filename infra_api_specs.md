## Backend Architecture & Implementation Plan: quest.ph

### 1. Guiding Principles & Technology Stack

This plan adheres to the specifications outlined in `project_specs.md` and `plan.md`.

*   **Principle:** Infrastructure should be declarative, version-controlled, and automated, minimizing manual intervention in cloud consoles.
*   **Backend Framework:** NestJS (TypeScript)
*   **Database:** Cloud Firestore
*   **Authentication:** Firebase Authentication
*   **Deployment Target:** Google Cloud Run (Serverless)
*   **Media Storage:** Google Cloud Storage
*   **Infrastructure as Code (IaC):** OpenTofu

### 2. Infrastructure as Code (IaC) Strategy with OpenTofu

We will use **OpenTofu** to define and manage all our cloud resources. This allows us to have a version-controlled, repeatable, and automated setup process.

**The `quest.ph_backend` repository will contain an `/opentofu` directory with the following structure:**

*   `opentofu/`
    *   `main.tf`: Main entrypoint, configures the Google Cloud provider.
    *   `variables.tf`: Defines input variables (project ID, region, etc.).
    *   `google_cloud.tf`: Defines all Google Cloud resources.
        *   Enabling required APIs (Cloud Run, Firestore, etc.).
        *   Configuring the Google Cloud Run service.
        *   Setting up the Google Cloud Storage bucket for user media.
        *   Setting up IAM service accounts and permissions for the NestJS backend.
    *   `firebase.tf`: Defines Firebase resources.
        *   Configuring Firebase Auth (enabling providers).
        *   Defining Firestore security rules (read from a separate `.rules` file).

**Workflow:**
1.  Configure the OpenTofu backend (e.g., using a Google Cloud Storage bucket to store the state file).
2.  Run `tofu plan` to preview changes.
3.  Run `tofu apply` to provision or update the infrastructure. This will be the primary way we interact with the cloud environment.

### 3. Firestore Data Models

This is the proposed structure for our NoSQL data in Cloud Firestore.

*   **`users` collection:**
    *   Document ID: `firebase_auth_uid`
    *   Fields:
        *   `email`: (string)
        *   `role`: (string) "client" or "freelancer"
        *   `displayName`: (string) User's full name
        *   `profilePictureUrl`: (string) Link to image in Google Cloud Storage
        *   `tagline`: (string) Freelancer's professional tagline
        *   `skills`: (array of strings) e.g., `["Flutter", "NestJS"]`
        *   `createdAt`: (timestamp)

*   **`jobs` collection:**
    *   Document ID: `auto-generated`
    *   Fields:
        *   `clientId`: (string) Foreign key to `users` collection
        *   `title`: (string)
        *   `summary`: (string)
        *   `budget`: (map) `{ min: 5000, max: 8000, currency: "USD" }`
        *   `duration`: (string) "3-6 Months"
        *   `experienceLevel`: (string) "Expert"
        *   `requiredSkills`: (array of strings)
        *   `status`: (string) "open", "in_progress", "completed"
        *   `createdAt`: (timestamp)

*   **`applications` sub-collection:**
    *   A sub-collection under each `job` document: `/jobs/{jobId}/applications`
    *   Document ID: `freelancer_uid`
    *   Fields:
        *   `status`: (string) "pending", "accepted", "rejected"
        *   `appliedAt`: (timestamp)

*   **`chats` collection:**
    *   Document ID: `auto-generated` (e.g., a composite key of sorted user UIDs: `uid1_uid2`)
    *   Fields:
        *   `participantIds`: (array of strings) `[uid1, uid2]`
        *   `lastMessage`: (map) `{ text: "Hello!", timestamp: ... }`

*   **`messages` sub-collection:**
    *   A sub-collection under each `chat` document: `/chats/{chatId}/messages`
    *   Document ID: `auto-generated`
    *   Fields:
        *   `senderId`: (string)
        *   `text`: (string)
        *   `timestamp`: (timestamp)

### 4. API Endpoint Documentation (RESTful API)

The NestJS backend will expose the following RESTful API, secured by JWTs obtained from Firebase Authentication.

---
#### **Auth Module (`/auth`)**
*   `POST /auth/register`
    *   **Description:** Creates a new user in Firebase Auth and a corresponding user document in Firestore.
    *   **Request Body:** `{ email, password, displayName, role }`
    *   **Response:** `{ uid, email, displayName, role }`
*   `GET /auth/me`
    *   **Description:** Retrieves the profile of the currently authenticated user. Requires authentication.
    *   **Response:** User object.

---
#### **Users & Profiles Module (`/users`)**
*   `GET /users/{userId}`
    *   **Description:** Retrieves the public profile of a specific user.
    *   **Response:** Public user object (excluding sensitive info).

---
#### **Jobs Module (`/jobs`)**
*   `POST /jobs`
    *   **Description:** Creates a new job posting. Requires authentication as a "client".
    *   **Request Body:** Job object data.
    *   **Response:** The newly created job object.
*   `GET /jobs`
    *   **Description:** Retrieves a list of all open job postings. Can be filtered.
    *   **Query Params:** `?skills=flutter,firebase`
    *   **Response:** Array of job objects.
*   `GET /jobs/{jobId}`
    *   **Description:** Retrieves a single job posting by its ID.
    *   **Response:** A single job object.
*   `PATCH /jobs/{jobId}`
    *   **Description:** Updates a job posting. Requires authentication as the job's owner.
    *   **Request Body:** `{ title?, summary?, ... }`
    *   **Response:** The updated job object.
*   `DELETE /jobs/{jobId}`
    *   **Description:** Deletes a job posting. Requires authentication as the job's owner.
    *   **Response:** `204 No Content`

---
#### **Applications Module (`/jobs/{jobId}/apply`)**
*   `POST /jobs/{jobId}/apply`
    *   **Description:** Allows a freelancer to apply for a job. Requires authentication as a "freelancer".
    *   **Response:** The new application object.

---
#### **Feed Module (`/feed`)**
*   `GET /feed`
    *   **Description:** Retrieves the dynamic "For You" feed based on the authenticated user's role.
    *   **Response:** An array of either Job cards or Freelancer cards.

---
#### **Messaging Module (`/chats`)**
*   `POST /chats`
    *   **Description:** Initiates a new chat with another user.
    *   **Request Body:** `{ recipientId }`
    *   **Response:** The new or existing chat object.
*   `GET /chats`
    *   **Description:** Retrieves a list of the current user's chats.
    *   **Response:** Array of chat objects.
*   `GET /chats/{chatId}/messages`
    *   **Description:** Retrieves the messages for a specific chat.
    *   **Response:** Array of message objects.
*   `POST /chats/{chatId}/messages`
    *   **Description:** Sends a new message in a chat.
    *   **Response:** The new message object.

---
### 5. Phased Implementation Plan

We will build and deploy the backend module by module. This replaces the "todos" MVP with a more relevant "slice" of the final application.

1.  **Phase 1: Foundation & IaC**
    *   Set up the OpenTofu scripts to provision the core Google Cloud and Firebase infrastructure.
    *   Run `tofu apply` to create the environment.
    *   Scaffold the NestJS project.
    *   Configure Firebase Admin SDK.
    *   **Accomplishments (as of August 20, 2025):**
        *   Created the `quest.ph_backend` directory.
        *   Installed NestJS CLI globally.
        *   Scaffolded the NestJS project inside `quest.ph_backend`.
        *   Created the `opentofu` directory within `quest.ph_backend`.

2.  **Phase 2: Authentication & Users**
    *   Implement the `/auth` module.
    *   Implement the `/users` module.
    *   Write unit and integration tests.
    *   Containerize the app with Docker and deploy to Cloud Run using a Cloud Build trigger.
    *   At this point, the Flutter app can be updated to authenticate against a real backend.

3.  **Phase 3: Core Job & Freelancer Features**
    *   Implement the `/jobs` module.
    *   Implement the `/feed` module (initially with simple logic).
    *   Deploy updates.

4.  **Phase 4: Application & Messaging Features**
    *   Implement the `/applications` and `/chats` modules.
    *   This phase may require a real-time component (e.g., WebSockets on Cloud Run or just polling from the client).

---
### 7. Secret Management Strategy

To ensure the highest level of security and maintainability, we will adhere to the following principles for secret management:

1.  **Centralized Storage:** All sensitive information (API keys, database credentials, etc.) will be stored securely in **Google Cloud Secret Manager**.
    *   Each distinct secret will be stored as its own entry (e.g., `database-password`, `stripe-api-key`). We will **not** consolidate multiple secrets into a single large object, as this compromises granular access control and auditability.

2.  **Runtime Injection (Cloud Run):** Secrets will be injected into our NestJS application running on Google Cloud Run as **environment variables**.
    *   Cloud Run provides native integration with Secret Manager, allowing us to map a secret directly to an environment variable in the container. This is the most secure and flexible method.
    *   This approach avoids embedding secrets directly into the Docker image or application code.

3.  **No Build-Time Compilation:** Secrets will **not** be fetched during the build process and compiled into the application's binary or Docker image.
    *   This prevents sensitive data from being exposed if the build artifact is compromised and allows for secret rotation without requiring a full application rebuild and redeployment.

4.  **Access Control:** Access to secrets in Secret Manager will be strictly controlled using Google Cloud IAM policies, adhering to the principle of least privilege.

### 6. Repository Structure

The project will be organized as a monorepo, with the frontend and backend projects co-located in the same Git repository but in separate top-level directories. This approach simplifies dependency management and cross-project consistency.

The high-level directory structure will be as follows:

'''
/home/ambots/vigossive/quest.ph/
├── lib/                     # Your Flutter app source code
├── pubspec.yaml
├── infra_api_specs.md       # This documentation file
├── quest.ph_backend/          # <--- NEW LOCATION FOR BACKEND
│   ├── opentofu/                # Our Infrastructure as Code scripts
│   │   ├── main.tf
│   │   └── ...
│   │
│   ├── src/                     # Our NestJS backend source code
│   │   ├── auth/                # Example: Auth module
│   │   ├── jobs/                # Example: Jobs module
│   │   ├── app.module.ts
│   │   └── main.ts
│   │
│   ├── .gitignore
│   ├── package.json
│   ├── nest-cli.json
│   ├── tsconfig.json
│   ├── tsconfig.build.json
│   ├── README.md
│   ├── eslint.config.mjs
│   ├── .prettierrc
│   └── test/
└── ...                      # All other existing Flutter files
'''