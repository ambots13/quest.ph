### quest.ph MVP+ Feature Plan

This document outlines the plan for the next phase of development, focusing on enhancing the job and application lifecycle management.

---

#### Phase 11: Job and Application Lifecycle Management

1.  **Refactor Main Navigation:**
    *   **Goal:** Create dedicated tabs for "My Applications" and "My Projects" for freelancers, and "Posted Jobs" and "Active Projects" for clients.
    *   **Action:**
        *   Modify the main navigation (`shell.dart`) to include two new tabs.
        *   The "Applications" tab will show jobs the freelancer has applied to.
        *   The "My Projects" tab will show jobs the freelancer has been accepted for.
        *   For clients, the "Manage" tab will be split into "Posted Jobs" and "Active Projects".

2.  **Implement "My Projects" Screen & Profile "Projects Done" Integration:**
    *   **Goal:** Create a dedicated screen to display a user's projects and integrate it with the profile page. For freelancers, this means transforming the "My Applications" button on their own profile to "Projects Done", leading to this new screen. For public profiles, this screen will also serve to display completed projects.
    *   **Sub-tasks:**
        *   **Frontend (Flutter) - UI:**
            *   Create a new `my_projects_screen.dart`.
            *   Implement the UI to display a list of projects a user has been involved in (as a freelancer: accepted, in-progress, completed; as a client: posted, in-progress, completed).
            *   Modify `profile_screen.dart`:
                *   Change the text and functionality of the existing "My Applications" button to "Projects Done".
                *   This button will navigate to the new `my_projects_screen.dart` when clicked by a freelancer viewing their own profile.
                *   Add a new section to public `ProfileScreen`s to display a list of *completed* projects for the user being viewed.
        *   **Backend (NestJS API) - Data Retrieval:**
            *   Create a new API endpoint (e.g., `GET /projects/my-projects`) that returns a list of jobs a freelancer has been accepted for (in-progress or completed), based on their UID.
            *   Create another API endpoint (e.g., `GET /projects/user/:userId/completed`) that returns a list of *completed* jobs for a specific user (either as a client or a freelancer) to be displayed on public profiles.

3.  **Implement Job Application Acceptance Flow:**
    *   **Goal:** Allow a client to accept one or more freelancers for a job.
    *   **Sub-tasks:**
        *   **Backend (NestJS API):**
            *   Add a `maxApplicants` field to the `Job` model (and DTOs) to allow clients to specify how many freelancers they want to hire for a job.
            *   Create a new API endpoint (e.g., `POST /jobs/:jobId/accept-applicant`) for a client to accept a freelancer's application.
            *   This endpoint will update the `applications` collection to mark the application as "accepted" and add the freelancer's ID to a new `acceptedFreelancers` array in the `jobs` document.
            *   The job `status` will be updated to "in-progress" once at least one applicant is accepted.
        *   **Frontend (Flutter):**
            *   **UI:** On the `JobDetailsScreen` (when viewed by the client), add an "Accept" button to each applicant in the applicant list.
            *   **Logic:** Implement the frontend logic to call the new backend API endpoint when the "Accept" button is pressed.
            *   **UI Update:** The UI should reflect the accepted status of the applicant.

4.  **Implement Job Completion and Archiving Flow:**
    *   **Goal:** Allow for a job to be marked as "completed" and archived for future reference.
    *   **Sub-tasks:**
        *   **Backend (NestJS API):**
            *   Create a new API endpoint (e.g., `POST /jobs/:jobId/complete`) for a client to mark a job as "completed".
            *   This endpoint will update the job's `status` to "completed".
            *   The job will not be deleted, but will be filtered out from the main job feeds.
        *   **Frontend (Flutter):**
            *   **UI:** On the `JobDetailsScreen` (when viewed by the client), add a "Mark as Complete" button.
            *   **Logic:** Implement the frontend logic to call the new backend API endpoint.
            *   **UI Update:** The UI should reflect the completed status of the job.
