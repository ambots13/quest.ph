import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import { onDocumentCreated } from 'firebase-functions/v2/firestore';

// Initialize Firebase Admin SDK if not already initialized
// This check is important for local development and testing, as well as for deployment
if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

/**
 * Cloud Function to increment the applicantCount on a job document
 * whenever a new applicant document is created in its subcollection.
 */
export const incrementJobApplicantCount = onDocumentCreated(
  {
    document: 'applications/{applicationId}', // Updated document path
    region: 'asia-southeast1',
  },
  async (event) => {
    const snapshot = event.data;
    if (!snapshot) {
      console.log('No data associated with the event');
      return;
    }

    const data = snapshot.data();
    const jobId = data.jobId; // Get jobId from the document data

    if (!jobId) {
      console.error('No jobId found in the application document:', snapshot.id);
      return;
    }

    const jobRef = db.collection('jobs').doc(jobId);

    try {
      await db.runTransaction(async (transaction) => {
        const jobDoc = await transaction.get(jobRef);

        if (!jobDoc.exists) {
          console.error('Job document does not exist:', jobId);
          return;
        }

        const currentApplicantCount = jobDoc.data()?.applicantCount || 0;
        transaction.update(jobRef, { applicantCount: currentApplicantCount + 1 });
        console.log(`Incremented applicant count for job ${jobId} to ${currentApplicantCount + 1}`);
      });
    } catch (error) {
      console.error('Error incrementing applicant count for job', jobId, ':', error);
    }
  }
);
