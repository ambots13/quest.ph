import { Injectable, Inject, NotFoundException } from '@nestjs/common';
import * as admin from 'firebase-admin';
import { CreateExperienceDto } from './dto/create-experience.dto';
import { UpdateExperienceDto } from './dto/update-experience.dto';

@Injectable()
export class ExperienceService {
  private firestore: admin.firestore.Firestore;
  private experienceCollection: admin.firestore.CollectionReference;

  constructor(@Inject('FIREBASE_ADMIN') private readonly firebaseApp: admin.app.App) {
    this.firestore = firebaseApp.firestore();
    this.experienceCollection = this.firestore.collection('user_profiles'); // This will be a subcollection
  }

  async create(userId: string, createExperienceDto: CreateExperienceDto) {
    const userRef = this.experienceCollection.doc(userId);
    const experienceRef = userRef.collection('experience').doc(); // Auto-generate ID
    await experienceRef.set({
      ...createExperienceDto,
      startDate: new Date(createExperienceDto.startDate),
      endDate: createExperienceDto.endDate ? new Date(createExperienceDto.endDate) : null,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    const newExperience = await experienceRef.get();
    return { id: newExperience.id, ...newExperience.data() };
  }

  async findAll(userId: string) {
    const userRef = this.experienceCollection.doc(userId);
    const snapshot = await userRef.collection('experience').orderBy('startDate', 'desc').get();
    if (snapshot.empty) {
      return [];
    }
    return snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
  }

  async findOne(userId: string, id: string) {
    const userRef = this.experienceCollection.doc(userId);
    const doc = await userRef.collection('experience').doc(id).get();
    if (!doc.exists) {
      throw new NotFoundException(`Experience with ID ${id} not found for user ${userId}`);
    }
    return { id: doc.id, ...doc.data() };
  }

  async update(userId: string, id: string, updateExperienceDto: UpdateExperienceDto) {
    const userRef = this.experienceCollection.doc(userId);
    const experienceRef = userRef.collection('experience').doc(id);
    const doc = await experienceRef.get();

    if (!doc.exists) {
      throw new NotFoundException(`Experience with ID ${id} not found for user ${userId}`);
    }

    const updateData: any = {
      ...updateExperienceDto,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    if (updateExperienceDto.startDate) {
      updateData.startDate = new Date(updateExperienceDto.startDate);
    }
    if (updateExperienceDto.endDate) {
      updateData.endDate = new Date(updateExperienceDto.endDate);
    } else if (updateExperienceDto.endDate === null) {
      updateData.endDate = null;
    }

    await experienceRef.update(updateData);
    const updatedExperience = await experienceRef.get();
    return { id: updatedExperience.id, ...updatedExperience.data() };
  }

  async remove(userId: string, id: string) {
    const userRef = this.experienceCollection.doc(userId);
    const experienceRef = userRef.collection('experience').doc(id);
    const doc = await experienceRef.get();

    if (!doc.exists) {
      throw new NotFoundException(`Experience with ID ${id} not found for user ${userId}`);
    }

    await experienceRef.delete();
    return { id };
  }
}
