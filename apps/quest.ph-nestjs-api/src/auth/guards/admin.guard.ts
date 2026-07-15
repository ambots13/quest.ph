import { CanActivate, ExecutionContext, Injectable, UnauthorizedException, Inject } from '@nestjs/common';
import * as admin from 'firebase-admin';

@Injectable()
export class AdminGuard implements CanActivate {
  private readonly firestore: admin.firestore.Firestore;

  constructor(@Inject('FIREBASE_ADMIN') private readonly firebaseAdmin: admin.app.App) {
    this.firestore = this.firebaseAdmin.firestore();
  }

  async canActivate(
    context: ExecutionContext,
  ): Promise<boolean> {
    const request = context.switchToHttp().getRequest();
    const userId = request.user?.uid; 

    if (!userId) {
      throw new UnauthorizedException('User not authenticated.');
    }

    const userProfileDoc = await this.firestore.collection('user_profiles').doc(userId).get();

    if (!userProfileDoc.exists) {
      throw new UnauthorizedException('User profile not found.');
    }

    const userProfile = userProfileDoc.data();
    if (!userProfile || !userProfile.isAdmin) {
      throw new UnauthorizedException('User is not an administrator.');
    }

    return true;
  }
}