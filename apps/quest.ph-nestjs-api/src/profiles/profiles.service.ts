import { Inject, Injectable } from '@nestjs/common';
import * as admin from 'firebase-admin';
import { CreatePaymentDetailsDto } from './dto/create-payment-details.dto';

@Injectable()
export class ProfilesService {
  private readonly storage: admin.storage.Storage;

  constructor(
    @Inject('FIREBASE_ADMIN') private readonly firebaseAdmin: admin.app.App,
  ) {
    this.storage = this.firebaseAdmin.storage();
  }

  async generateUploadUrl(userId: string, fileName: string): Promise<string> {
    const bucket = this.storage.bucket();
    const filePath = `profile_pictures/${userId}/${fileName}`;
    const file = bucket.file(filePath);

    const options = {
      version: 'v4' as const,
      action: 'write' as const,
      expires: Date.now() + 15 * 60 * 1000, // 15 minutes
      contentType: 'application/octet-stream',
      predefinedAcl: 'publicRead' as const,
    };

    const [url] = await file.getSignedUrl(options);
    return url;
  }

  getPublicUrl(userId: string, fileName: string): string {
    const bucketName = this.storage.bucket().name;
    const filePath = `profile_pictures/${userId}/${fileName}`;
    return `https://storage.googleapis.com/${bucketName}/${filePath}`;
  }

  async savePaymentDetails(userId: string, details: CreatePaymentDetailsDto) {
    const userRef = this.firebaseAdmin.firestore().collection('users').doc(userId);
    // Saving to a subcollection 'private' with doc 'payment_details'
    await userRef.collection('private').doc('payment_details').set(details);
    return { message: 'Payment details saved successfully' };
  }

  async getPaymentDetails(userId: string) {
    const doc = await this.firebaseAdmin.firestore()
      .collection('users')
      .doc(userId)
      .collection('private')
      .doc('payment_details')
      .get();

    if (!doc.exists) {
      return null;
    }
    return doc.data();
  }
}
