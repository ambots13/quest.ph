import { Module } from '@nestjs/common';
import { AuthService } from './auth.service';
import { AuthController } from './auth.controller';
import { FirebaseModule } from '../firebase/firebase.module'; // Import FirebaseModule

@Module({
  imports: [FirebaseModule], // Import FirebaseModule here
  providers: [AuthService],
  controllers: [AuthController]
})
export class AuthModule {}
