import { onSchedule } from 'firebase-functions/v2/scheduler';
import { NestFactory } from '@nestjs/core';
import { AppModule } from '../app.module';
import { DisputesService } from '../disputes/disputes.service';

export const autoForfeitDisputes = onSchedule('every 6 hours', async (event) => {
  const app = await NestFactory.createApplicationContext(AppModule);
  const disputesService = app.get(DisputesService);

  try {
    await disputesService.autoForfeitDisputes();
    console.log('Auto-forfeit disputes function executed successfully.');
  } catch (error) {
    console.error('Error in auto-forfeit disputes function:', error);
  } finally {
    await app.close();
  }
});