import { Inject, Injectable, NotFoundException } from '@nestjs/common';
import * as admin from 'firebase-admin';
import { CreateTodoDto } from './dto/create-todo.dto';
import { UpdateTodoDto } from './dto/update-todo.dto';

@Injectable()
export class TodosService {
  private readonly firestore: admin.firestore.Firestore;
  private readonly collection: admin.firestore.CollectionReference<admin.firestore.DocumentData>;

  constructor(
    @Inject('FIREBASE_ADMIN') private readonly firebaseAdmin: admin.app.App,
  ) {
    this.firestore = this.firebaseAdmin.firestore();
    this.collection = this.firestore.collection('todos');
  }

  async create(createTodoDto: CreateTodoDto) {
    const docRef = this.collection.doc();
    const newTodoData = {
      ...createTodoDto,
      id: docRef.id,
      completed: createTodoDto.completed ?? false,
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
    };
    await docRef.set(newTodoData);
    const createdDoc = await docRef.get();
    return createdDoc.data();
  }

  async findAll() {
    const snapshot = await this.collection.orderBy('createdAt', 'desc').get();
    if (snapshot.empty) {
      return [];
    }
    return snapshot.docs.map((doc) => {
      console.log('Doc ID:', doc.id, 'Doc Data:', doc.data()); // Debug print
      return {
        id: doc.id,
        ...doc.data(),
      };
    });
  }

  async findOne(id: string) {
    const docRef = this.collection.doc(id);
    const doc = await docRef.get();

    if (!doc.exists) {
      throw new NotFoundException(`Todo with ID "${id}" not found`);
    }

    return { id: doc.id, ...doc.data() };
  }

  async update(id: string, updateTodoDto: UpdateTodoDto) {
    const docRef = this.collection.doc(id);
    const doc = await docRef.get();

    if (!doc.exists) {
      throw new NotFoundException(`Todo with ID "${id}" not found`);
    }

    await docRef.update({ ...updateTodoDto });
    return { id, ...updateTodoDto };
  }

  async remove(id: string) {
    const docRef = this.collection.doc(id);
    const doc = await docRef.get();

    if (!doc.exists) {
      throw new NotFoundException(`Todo with ID "${id}" not found`);
    }

    await docRef.delete();
    return { message: `Todo with ID "${id}" successfully deleted` };
  }
}