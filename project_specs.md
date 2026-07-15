# Project Specifications

## Project Name: quest.ph

This document outlines the core technologies and infrastructure choices for the mobile-first freelance application with a TikTok-like scrolling feed.

## 1. Mobile Frontend
*   **Technology:** Flutter (Dart)
    *   Chosen for its excellent performance, rich UI capabilities, and single codebase for both iOS and Android, crucial for a smooth, high-frame-rate scrolling experience with media content.

## 2. Backend API
*   **Technology:** NestJS (TypeScript) - now part of the monorepo, deployed as a serverless service on Google Cloud Run.
    *   NestJS provides a structured, scalable, and maintainable TypeScript-based backend.
    *   **Google Cloud Run:** A fully managed serverless platform that allows you to deploy containerized applications. It scales automatically, including scaling to zero, and offers a generous free tier.
    *   This choice provides a unified ecosystem with Firebase (Cloud Firestore, Firebase Hosting) and simplifies authentication and service account management.
    *   Infrastructure as Code (IaC) can be managed using Google Cloud Build, Cloud Deploy, or Terraform.

## 3. Database & Backend Services
*   **Technology:** Cloud Firestore
    *   Cloud Firestore is a flexible, scalable NoSQL document database from Google Firebase.
    *   It offers a generous free tier and is fully managed, simplifying database operations.
    *   It provides powerful querying capabilities and real-time data synchronization, which is beneficial for dynamic content feeds.
    *   Integrates seamlessly with Firebase Authentication for user management.

## 4. Media Storage & Delivery
*   **Technology:** Firebase Hosting (for web app) & Amazon S3 (for user media)
    *   **Firebase Hosting:** Provides fast, secure, and reliable hosting for your Flutter web application, including a free `web.app` subdomain.
    *   **Amazon S3:** Continues to provide highly scalable, durable, and secure object storage for user-uploaded images and videos. It's a serverless service with a free tier.
    *   Both services support Infrastructure as Code (Firebase via `firebase.json`, S3 via AWS CDK).

## 5. Authentication Page
*   **Look & Feel:** Clean, modern, and minimalist design, prioritizing user experience and ease of use.
*   **Key Elements:
    *   **App Branding:** Clear display of app logo and name.
    *   **Welcome Message:** Engaging text (e.g., "Welcome Back!", "Join the Community").
    *   **Input Fields:** Dedicated fields for Email/Username and Password.
    *   **Password Management:** "Forgot Password?" link for recovery.
    *   **Account Creation:** Prominent "Sign Up" link or button for new users.
    *   **Email Verification:** New users are required to verify their email address after registration to access the main application.
    *   **Social Login:** Options for quick sign-in via popular providers (e.g., Google, Apple, Facebook).
    *   **Remember Me:** Optional checkbox for persistent login.
    *   **Call-to-Action:** Clear and distinct "Login" or "Sign In" button.
    *   **Error Handling:** Clear, concise, and user-friendly error messages for invalid credentials or other issues.

## 6. Project Theme
*   **Overall Aesthetic:** Modern, clean, professional, and visually appealing, ensuring a consistent user experience across all platforms.
*   **Color Palette:**
    *   Define primary, secondary, accent, background, and text colors.
    *   Aim for a harmonious and accessible color scheme (e.g., Material Design inspired, or a specific brand identity).
*   **Typography:**
    *   Select primary and secondary font families (e.g., sans-serif for body text, a complementary font for headings).
    *   Establish a consistent typographic scale for headings (H1-H6), body text, captions, and buttons.
*   **Iconography:**
    *   Maintain a consistent icon style (e.g., filled, outlined, rounded).
    *   Utilize a well-known icon library (e.g., Material Icons, Font Awesome).
*   **Spacing & Layout:**
    *   Implement a consistent spacing system (e.g., 4-point or 8-point grid) for padding, margins, and component separation.
    *   Ensure responsive layouts that adapt gracefully to different screen sizes.
*   **Component Styling:**
    *   Define consistent visual styles for common UI components such as buttons, input fields, cards, navigation bars, and dialogs.
*   **Animations & Transitions:
    *   Incorporate subtle and smooth animations and transitions to enhance user interaction and provide a polished feel.

## 7. Post-Login UI/UX: The Main Application Shell

### a. Bottom Navigation Bar

This is the primary navigation tool, fixed at the bottom of the screen for easy thumb access. It will feature five clear, universally understood icons:

*   **Home (Feed):** A **house icon**. This is the landing screen, displaying the dynamic "For You" feed.
*   **Search:** A **magnifying glass icon**. This opens a dedicated screen for advanced searching.
*   **Create / Manage:** A central, slightly more prominent **plus (+)** icon.
    *   **For Clients:** Tapping this opens the "Post a New Job" form.
    *   **For Freelancers:** Tapping this opens their "My Projects" dashboard, showing active applications and ongoing work.
*   **Messages:** A **chat bubble icon**. This opens the inbox for all user-to-user communication.
*   **Profile:** A **person/avatar icon**. This leads to the user's own profile page for viewing and editing.

### b. The "For You" Feed (Home Screen)

This is a full-screen, vertically scrolling feed of interactive "cards." Each card is designed to be visually engaging and provide key information at a glance.

**If the user is a Client (seeing Freelancer Cards):**

*   **Layout:** Each card is a visual showcase. The top half features a short, auto-playing **introductory video** or a high-quality profile image from the freelancer.
*   **Information Overlay:** At the bottom of the card, overlayed on the video/image, is a semi-transparent gradient to ensure text is readable. This area contains:
    *   **Freelancer Name:** Large and bold.
    *   **Tagline:** e.g., "Expert Flutter Developer & UI/UX Designer".
    *   **Star Rating:** e.g., "⭐️ 4.9 (12 projects)".
    *   **Key Skills:** Displayed as styled tags (e.g., `Flutter`, `Firebase`, `UI/UX`).
*   **Actions (on the right side, vertically aligned):
    *   **"Invite" Button:** A prominent button with an icon (like a paper plane) to quickly invite the freelancer to a job.
    *   **"View Profile" Link:** A less prominent text link below the invite button.

**If the user is a Freelancer (seeing Job Cards):**

*   **Layout:** The card is clean and professional, focusing on text and clarity. The top of the card features the **client's logo and company name**.
    *   **Content:**
    *   **Job Title:** The main headline, large and bold (e.g., "Full-Stack Developer for E-commerce App").
    *   **Job Summary:** A 2-3 line summary of the project.
    *   **Key Info:** A horizontal row with icons and text for:
        *   **Budget:** 💰 "$5,000 - \$8,000"
        *   **Duration:** ⏳ "3-6 Months"
        *   **Experience Level:** 📈 "Expert"
    *   **Required Skills:** Displayed as styled tags.
*   **Actions (at the bottom of the card):
    *   **"Apply Now" Button:** A full-width, prominent button.
    *   **"Save for Later" Link:** A text link with a bookmark icon next to the apply button.

### c. Dynamic Feed Content based on User Role

The content displayed in the 'For You' feed will be dynamically adjusted based on the logged-in user's designated role (Freelancer or Client).

*   **Role Determination:** The user's role will be determined during the sign-up process and stored in their user profile (e.g., in Cloud Firestore).
*   **Conditional Rendering:**
    *   If the logged-in user's role is 'Client', the 'For You' feed will exclusively display **Freelancer Cards**. Job Cards will be hidden.
    *   If the logged-in user's role is 'Freelancer', the 'For You' feed will exclusively display **Job Cards**. Freelancer Cards will be hidden.
*   **Implementation Suggestion:**
    *   The `FeedScreen` will listen to changes in the user's role (e.g., via a state management solution like Provider, Riverpod, or BLoC, or directly from a user service).
    *   Based on the user's role, the `ListView` in `FeedScreen` will conditionally render either a stream of `JobCard` widgets or `FreelancerCard` widgets. This can be achieved by having two separate `ListView.builder` or `StreamBuilder` widgets, one for each type, and showing only the relevant one.
    *   This approach ensures that the UI is always tailored to the user's primary objective (finding talent or finding work).

## 8. Monorepo Structure

*   **Tooling:** Nx (for overall monorepo management), @nxrocks/nx-flutter (for Flutter projects), @nx/nest (for NestJS projects).
*   **Structure:** The project is organized as a monorepo with applications located in the `apps/` directory.
    *   `apps/quest.ph-flutter-app/`: Contains the Flutter mobile application.
    *   `apps/quest.ph-nestjs-api/`: Contains the NestJS backend API.

## Notes on Implementation Progress:

### Frontend (Flutter):
*   **Basic Structure:** Implemented (main shell, bottom navigation, dynamic feed).
*   **Authentication Page:**
    *   Basic UI elements (email/password fields, login/signup/forgot password buttons): **Done.**
    *   Social Login: **Done (placeholders).**
    *   "Remember Me" functionality: **Done.**
    *   Robust error handling: **Done (basic).**
    *   Styling (clean, modern, minimalist): **Done.**
*   **Project Theme:**
    *   Color Palette: **Done (professional theme applied).**
    *   Typography: **Done (Plus Jakarta Sans applied).**
    *   Consistent Component Styling: **Done.**
    *   **Refactoring:** Theme definition moved to `lib/app_theme.dart` for easier updates. **Done.**
    *   **Note:** Theme changes require a full hot restart (R) or re-run to be visible.
*   **Detailed Card Layouts (`JobCard`, `FreelancerCard`):
    *   `JobCard`: **Done (parameterized with dummy data, Apply Now and Save for Later actions implemented).**
    *   `FreelancerCard`: **Done (parameterized with dummy data, Invite and View Profile actions implemented).**
*   **Other Screens:**
    *   `create_manage_screen.dart`: **Done (Post a New Job Form and My Projects Dashboard implemented with detailed fields/lists).**
    *   `messages_screen.dart`: **Done (message list and chat view implemented with dummy data).**
    *   `profile_screen.dart`: **Done (profile details and edit screen implemented with dummy data).**
    *   `search_screen.dart`: **Done (Search functionality implemented with dynamic filters from the backend. The default search category is based on the user's role, and the job category is displayed in the job details screen and job card).**
*   **Data Fetching & State Management:**
    *   Data Models (`Job`, `Freelancer`, `Message`, `UserProfile`): **Done.**
    *   API Service (mock data): **Done.**
    *   Integration with UI (`FeedScreen`, `MessagesScreen`, `ProfileScreen`, `CreateManageScreen`, `SearchScreen`): **Done.**

### Backend, Database, Storage:
*   These components are now part of this monorepo. Their implementation status will be tracked here.