import { Injectable } from '@nestjs/common';
import { Firestore } from '@google-cloud/firestore';

@Injectable()
export class FiltersService {
  private firestore: Firestore;

  constructor() {
    this.firestore = new Firestore();
  }

  async getFilters() {
    const jobsSnapshot = await this.firestore.collection('jobs').get();
    const jobCategories = new Set<string>();
    jobsSnapshot.forEach(doc => {
      const data = doc.data();
      if (data.category) {
        jobCategories.add(data.category);
      }
    });

    const usersSnapshot = await this.firestore.collection('user_profiles').get();
    const freelancerSkills = new Set<string>();
    usersSnapshot.forEach(doc => {
      const data = doc.data();
      if (data.skills && Array.isArray(data.skills)) {
        data.skills.forEach(skill => freelancerSkills.add(skill));
      }
    });

    return {
      jobCategories: [...jobCategories],
      freelancerSkills: [...freelancerSkills],
    };
  }
}
