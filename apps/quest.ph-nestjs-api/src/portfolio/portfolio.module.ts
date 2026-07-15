import { Module } from '@nestjs/common';
import { PortfolioService } from './portfolio.service';
import { PortfolioController } from './portfolio.controller';
import { ProfilesModule } from '../profiles/profiles.module'; // Import ProfilesModule

@Module({
  imports: [ProfilesModule], // Add ProfilesModule here
  controllers: [PortfolioController],
  providers: [PortfolioService],
  exports: [PortfolioService],
})
export class PortfolioModule {}
