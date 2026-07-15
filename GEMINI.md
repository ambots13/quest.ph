## Project Overview

This is a Flutter application with a NestJS backend. The project is named "quest.ph" and appears to be a platform for freelancers and clients to connect.

## Monorepo Structure

This project is organized as a monorepo using Nx.

*   **Tooling:** Nx (for overall monorepo management), `@nxrocks/nx-flutter` (for Flutter projects), `@nx/nest` (for NestJS projects).
*   **Applications:**
    *   `apps/quest.ph-flutter-app/`: Contains the Flutter mobile application.
    *   `apps/quest.ph-nestjs-api/`: Contains the NestJS backend API.

**Frontend:**

*   **Framework:** Flutter
*   **State Management:** Provider
*   **Key Libraries:**
    *   `google_fonts`: For custom fonts.
*   **Structure:** (Located in `apps/quest.ph-flutter-app/`)
    *   `lib/`: Contains the main application code.
        *   `main.dart`: The entry point of the application.
        *   `shell.dart`: The main application shell.
        *   `screens/`: Contains the different screens of the application.
        *   `models/`: Contains the data models for the application.
        *   `services/`: Contains services for interacting with the backend.
        *   `widgets/`: Contains reusable widgets.

**Backend:**

*   **Framework:** NestJS
*   **Database:** Firestore
*   **Authentication:** Firebase Authentication
*   **Infrastructure:** Google Cloud Platform, managed with OpenTofu.
*   **Key Libraries:**
    *   `@nestjs/core`: The core NestJS library.
*   **Structure:** (Located in `apps/quest.ph-nestjs-api/`)
    *   `src/`: Contains the main application code.
        *   `main.ts`: The entry point of the application.
        *   `app.module.ts`: The root module of the application.
    *   `opentofu/`: Contains the OpenTofu configuration for the infrastructure.

## Building and Running

**Flutter:**

To run the Flutter application, use the following Nx command:

```bash
nx run quest.ph-flutter-app:serve
```

**Backend:**

To run the backend application, use the following Nx command:

```bash
nx run quest.ph-nestjs-api:serve
```

To install dependencies for both applications (after cloning the repo), run:

```bash
npm install
```

## Development Conventions

*   The project uses the default Flutter linting rules.
*   The backend uses Prettier for code formatting.
*   The infrastructure is managed with OpenTofu.

## Deployment

The backend is deployed on Google Cloud Run. The project ID is `quest-ph`.
