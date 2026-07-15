import { Inject, Injectable, NotFoundException } from '@nestjs/common';
import * as admin from 'firebase-admin';

@Injectable()
export class JobsService {
  private readonly db: admin.firestore.Firestore;

  constructor(@Inject('FIREBASE_ADMIN') private readonly firebaseAdmin: admin.app.App) {
    this.db = firebaseAdmin.firestore();
  }

  async createJob(jobData: any): Promise<any> {
    const jobRef = await this.db.collection('jobs').add({
      ...jobData,
      acceptedFreelancerId: jobData.acceptedFreelancerId || null,
      completedByClient: jobData.completedByClient || false,
      completedByFreelancer: jobData.completedByFreelancer || false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    const jobDoc = await jobRef.get();
    return { id: jobDoc.id, ...jobDoc.data() };
  }

  async findAllJobs(postedBy?: string): Promise<any[]> {
    let query: admin.firestore.Query = this.db.collection('jobs');
    if (postedBy) {
      query = query.where('postedBy', '==', postedBy);
    }
    const jobsSnapshot = await query.get();
    return jobsSnapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
  }

  async findJobById(id: string): Promise<any> {
    const jobDoc = await this.db.collection('jobs').doc(id).get();
    if (!jobDoc.exists) {
      throw new NotFoundException(`Job with ID ${id} not found`);
    }
    return { id: jobDoc.id, ...jobDoc.data() };
  }

  async updateJob(id: string, jobData: any): Promise<any> {
    const jobRef = this.db.collection('jobs').doc(id);
    await jobRef.update(jobData);
    const updatedJobDoc = await jobRef.get();
    return { id: updatedJobDoc.id, ...updatedJobDoc.data() };
  }

  async deleteJob(id: string): Promise<void> {
    await this.db.collection('jobs').doc(id).delete();
  }

  async acceptApplicant(jobId: string, applicantId: string): Promise<any> {
    const jobRef = this.db.collection('jobs').doc(jobId);
    await jobRef.update({
      acceptedFreelancerId: applicantId,
      status: 'in-progress',
    });
    const updatedJobDoc = await jobRef.get();
    return { id: updatedJobDoc.id, ...updatedJobDoc.data() };
  }

  async applyForJob(jobId: string, userId: string): Promise<void> {
    const jobRef = this.db.collection('jobs').doc(jobId);
    const applicationRef = this.db.collection('applications').doc(`${jobId}_${userId}`);

    await this.db.runTransaction(async (transaction) => {
      const jobDoc = await transaction.get(jobRef);
      if (!jobDoc.exists) {
        throw new NotFoundException(`Job with ID ${jobId} not found`);
      }

      const applicationDoc = await transaction.get(applicationRef);
      if (applicationDoc.exists) {
        throw new Error('You have already applied for this job.');
      }

      transaction.update(jobRef, {
        applicantCount: admin.firestore.FieldValue.increment(1),
      });

      transaction.set(applicationRef, {
        jobId,
        applicantId: userId,
        appliedAt: admin.firestore.FieldValue.serverTimestamp(),
        status: 'submitted',
      });
    });
  }

  async cancelApplication(jobId: string, userId: string): Promise<void> {
    const jobRef = this.db.collection('jobs').doc(jobId);
    const applicationRef = this.db.collection('applications').doc(`${jobId}_${userId}`);

    await this.db.runTransaction(async (transaction) => {
      const jobDoc = await transaction.get(jobRef);
      if (!jobDoc.exists) {
        throw new NotFoundException(`Job with ID ${jobId} not found`);
      }

      const applicationDoc = await transaction.get(applicationRef);
      if (!applicationDoc.exists) {
        throw new NotFoundException('Application not found.');
      }

      // Decrement applicant count if greater than 0
      const currentApplicantCount = jobDoc.data()?.applicantCount || 0;
      if (currentApplicantCount > 0) {
        transaction.update(jobRef, {
          applicantCount: admin.firestore.FieldValue.increment(-1),
        });
      }

      transaction.delete(applicationRef);
    });
  }

  async getAppliedJobs(userId: string): Promise<any[]> {
    const applicationsSnapshot = await this.db.collection('applications')
      .where('applicantId', '==', userId)
      .get();

    if (applicationsSnapshot.docs.length === 0) {
      return [];
    }

    const jobIds = applicationsSnapshot.docs.map(doc => doc.data().jobId);
    const jobsSnapshot = await this.db.collection('jobs')
      .where(admin.firestore.FieldPath.documentId(), 'in', jobIds)
      .get();

    return jobsSnapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
  }

  async countClientProjects(clientId: string): Promise<number> {
    const snapshot = await this.db.collection('jobs')
      .where('postedBy', '==', clientId)
      .where('status', '==', 'completed') // Assuming 'completed' status for projects
      .where('completedByClient', '==', true)
      .get();
    return snapshot.size;
  }

  async countFreelancerProjects(freelancerId: string): Promise<number> {
    const snapshot = await this.db.collection('jobs')
      .where('acceptedFreelancerId', '==', freelancerId)
      .where('status', '==', 'completed') // Assuming 'completed' status for projects
      .where('completedByFreelancer', '==', true)
      .get();
    return snapshot.size;
  }

  async countClientJobs(clientId: string): Promise<number> {
    const snapshot = await this.db.collection('jobs')
      .where('postedBy', '==', clientId)
      .get();
    return snapshot.size;
  }
}