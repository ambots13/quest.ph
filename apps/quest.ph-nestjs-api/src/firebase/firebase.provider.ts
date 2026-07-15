import * as admin from 'firebase-admin';
import { SecretManagerServiceClient } from '@google-cloud/secret-manager';

export const firebaseProvider = {
  provide: 'FIREBASE_ADMIN',
  useFactory: async () => {
    try {
      console.log('Initializing Firebase Provider...');
      const secretManagerClient = new SecretManagerServiceClient();
      const secretName = 'projects/quest-ph/secrets/firebase-admin-key/versions/latest';
      console.log('Fetching secret from Secret Manager...');
      const [version] = await secretManagerClient.accessSecretVersion({
        name: secretName,
      });
      console.log('Secret fetched successfully.');

      if (!version || !version.payload || !version.payload.data) {
        console.error('Secret payload is empty or invalid.');
        throw new Error('Could not access Firebase admin key from Secret Manager.');
      }

      console.log('Parsing secret...');
      const serviceAccountString = version.payload.data.toString();
      const serviceAccount = JSON.parse(serviceAccountString);
      console.log('Secret parsed successfully.');

      console.log('Initializing Firebase App...');
      const firebaseApp = admin.initializeApp({
        credential: admin.credential.cert(serviceAccount),
        storageBucket: 'quest-ph.firebasestorage.app',
      });
      console.log('Firebase App initialized successfully.');
      return firebaseApp;
    } catch (error) {
      console.error('Error during Firebase initialization:', error);
      throw error; // Re-throw the error to ensure the application fails to start
    }
  },
};
