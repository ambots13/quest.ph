import { Injectable, Inject } from '@nestjs/common';
import * as admin from 'firebase-admin';

@Injectable()
export class ProjectsService {
  private readonly db: admin.firestore.Firestore;

  constructor(@Inject('FIREBASE_ADMIN') private readonly firebaseAdmin: admin.app.App) {
    this.db = firebaseAdmin.firestore();
  }

  async getFreelancerProjects(freelancerId: string): Promise<any[]> {
    const snapshot = await this.db.collection('jobs')
      .where('acceptedFreelancerId', '==', freelancerId)
      .get();
    return snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
  }

  async getCompletedProjects(userId: string): Promise<any[]> {
    const freelancerSnapshot = await this.db.collection('jobs')
      .where('acceptedFreelancerId', '==', userId)
      .where('status', '==', 'completed')
      .get();

    const clientSnapshot = await this.db.collection('jobs')
      .where('postedBy', '==', userId)
      .where('status', '==', 'completed')
      .get();

    const freelancerProjects = freelancerSnapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
    const clientProjects = clientSnapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));

    return [...freelancerProjects, ...clientProjects];
  }
}
