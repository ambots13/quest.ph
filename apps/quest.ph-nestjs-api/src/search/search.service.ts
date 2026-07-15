import { Injectable } from '@nestjs/common';
import * as admin from 'firebase-admin';

@Injectable()
export class SearchService {
  async search(query: string, category?: string, filters: string[] = []) {
    const firestore = admin.firestore();
    const lowerCaseQuery = query ? query.toLowerCase() : '';

    let jobs = [];
    let freelancers = [];

    if (category === 'Jobs' || !category) {
      let jobsQuery: admin.firestore.Query = firestore.collection('jobs');
      if (query) {
        jobsQuery = jobsQuery
          .where('title', '>=', lowerCaseQuery)
          .where('title', '<=', lowerCaseQuery + '\uf8ff');
      }
      if (category === 'Jobs' && filters.length > 0) {
        jobsQuery = jobsQuery.where('category', 'in', filters);
      }
      const jobResults = await jobsQuery.get();
      jobs = jobResults.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));
    }

    if (category === 'Freelancers' || !category) {
      let userProfilesQuery: admin.firestore.Query = firestore.collection('user_profiles');
      if (query) {
        userProfilesQuery = userProfilesQuery
          .where('displayName', '>=', lowerCaseQuery)
          .where('displayName', '<=', lowerCaseQuery + '\uf8ff');
      }
      userProfilesQuery = userProfilesQuery.where('userRole', '==', 'freelancer');
      if (category === 'Freelancers' && filters.length > 0) {
        userProfilesQuery = userProfilesQuery.where('skills', 'array-contains-any', filters);
      }
      const freelancerResults = await userProfilesQuery.get();
      freelancers = freelancerResults.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));
    }

    return { jobs, freelancers };
  }
}
