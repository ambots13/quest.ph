import { Inject, Injectable, HttpException, HttpStatus } from '@nestjs/common';
import * as admin from 'firebase-admin';
import { CreateUserDto } from './dto/create-user.dto';

@Injectable()
export class AuthService {
  constructor(
    @Inject('FIREBASE_ADMIN') private readonly firebaseAdmin: admin.app.App,
  ) {}

  async createCustomToken(uid: string): Promise<string> {
    try {
      return await this.firebaseAdmin.auth().createCustomToken(uid);
    } catch (error) {
      console.error('Error creating custom token:', error);
      throw new HttpException(
        'An internal error occurred',
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }

  async register(createUserDto: CreateUserDto) {
    const { email, password } = createUserDto;
    try {
      const userRecord = await this.firebaseAdmin.auth().createUser({
        email,
        password,
      });

      // Return a subset of the user record
      return {
        uid: userRecord.uid,
        email: userRecord.email,
      };
    } catch (error) {
      if (error.code === 'auth/email-already-exists') {
        throw new HttpException('Email already exists', HttpStatus.CONFLICT);
      }
      // Log the full error for debugging purposes
      console.error('Error during user registration:', error);
      throw new HttpException(
        'An internal error occurred',
        HttpStatus.INTERNAL_SERVER_ERROR,
      );
    }
  }
}