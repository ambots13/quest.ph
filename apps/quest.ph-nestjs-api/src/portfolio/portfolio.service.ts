import { Injectable, Inject, NotFoundException } from '@nestjs/common';
import * as admin from 'firebase-admin';
import { CreatePortfolioDto } from './dto/create-portfolio.dto';
import { UpdatePortfolioDto } from './dto/update-portfolio.dto';

@Injectable()
export class PortfolioService {
  private firestore: admin.firestore.Firestore;
  private portfolioCollection: admin.firestore.CollectionReference;

  constructor(@Inject('FIREBASE_ADMIN') private readonly firebaseApp: admin.app.App) {
    this.firestore = firebaseApp.firestore();
    this.portfolioCollection = this.firestore.collection('user_profiles');
  }

  async create(userId: string, createPortfolioDto: CreatePortfolioDto) {
    const userRef = this.portfolioCollection.doc(userId);
    const portfolioRef = userRef.collection('portfolio').doc();
    await portfolioRef.set({
      ...createPortfolioDto,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    });
    const newPortfolioItem = await portfolioRef.get();
    return { id: newPortfolioItem.id, ...newPortfolioItem.data() };
  }

  async findAll(userId: string) {
    const userRef = this.portfolioCollection.doc(userId);
    const snapshot = await userRef.collection('portfolio').orderBy('createdAt', 'desc').get();
    if (snapshot.empty) {
      return [];
    }
    return snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));
  }

  async findOne(userId: string, id: string) {
    const userRef = this.portfolioCollection.doc(userId);
    const doc = await userRef.collection('portfolio').doc(id).get();
    if (!doc.exists) {
      throw new NotFoundException(`Portfolio item with ID ${id} not found for user ${userId}`);
    }
    return { id: doc.id, ...doc.data() };
  }

  async update(userId: string, id: string, updatePortfolioDto: UpdatePortfolioDto) {
    const userRef = this.portfolioCollection.doc(userId);
    const portfolioRef = userRef.collection('portfolio').doc(id);
    const doc = await portfolioRef.get();

    if (!doc.exists) {
      throw new NotFoundException(`Portfolio item with ID ${id} not found for user ${userId}`);
    }

    const updateData: any = {
      ...updatePortfolioDto,
      updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    };

    await portfolioRef.update(updateData);
    const updatedPortfolioItem = await portfolioRef.get();
    return { id: updatedPortfolioItem.id, ...updatedPortfolioItem.data() };
  }

  async remove(userId: string, id: string) {
    const userRef = this.portfolioCollection.doc(userId);
    const portfolioRef = userRef.collection('portfolio').doc(id);
    const doc = await portfolioRef.get();

    if (!doc.exists) {
      throw new NotFoundException(`Portfolio item with ID ${id} not found for user ${userId}`);
    }

    await portfolioRef.delete();
    return { id };
  }
}
