import { Module } from '@nestjs/common';
import { ConfigModule } from '@nestjs/config';
import { AppController } from './app.controller';
import { AppService } from './app.service';
import { AuthModule } from './auth/auth.module';
import { TodosModule } from './todos/todos.module';
import { FirebaseModule } from './firebase/firebase.module'; // Import FirebaseModule
import { JobsModule } from './jobs/jobs.module';
import { SearchModule } from './search/search.module';
import { FiltersModule } from './filters/filters.module';
import { ProfilesModule } from './profiles/profiles.module';
import { ProjectsModule } from './projects/projects.module';
import { ExperienceModule } from './experience/experience.module';
import { PortfolioModule } from './portfolio/portfolio.module';
import { XenditModule } from './xendit/xendit.module';
import { PaymentsModule } from './payments/payments.module';
import { DisputesModule } from './disputes/disputes.module';

@Module({
  imports: [
    ConfigModule.forRoot({
      isGlobal: true,
    }),
    AuthModule,
    TodosModule,
    FirebaseModule,
    JobsModule,
    SearchModule,
    FiltersModule,
    ProfilesModule,
    ProjectsModule,
    ExperienceModule,
    PortfolioModule,
    XenditModule,
    PaymentsModule,
    DisputesModule, // Add DisputesModule here
  ], // Add FirebaseModule here
  controllers: [AppController],
  providers: [AppService], // Remove firebaseProvider from here
})
export class AppModule {}
