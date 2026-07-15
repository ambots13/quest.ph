import { Module } from '@nestjs/common';
import { PaymentsController } from './payments.controller';
import { PaymentsService } from './payments.service';
import { XenditModule } from '../xendit/xendit.module';
import { ProfilesModule } from '../profiles/profiles.module';

@Module({
  imports: [XenditModule, ProfilesModule],
  controllers: [PaymentsController],
  providers: [PaymentsService]
})
export class PaymentsModule {}
