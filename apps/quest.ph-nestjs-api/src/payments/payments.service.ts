import { Inject, Injectable, ForbiddenException, NotFoundException, BadRequestException } from '@nestjs/common';
import * as admin from 'firebase-admin';
import { XenditService } from '../xendit/xendit.service';
import { ProfilesService } from '../profiles/profiles.service';

@Injectable()
export class PaymentsService {
  constructor(
    @Inject('FIREBASE_ADMIN') private readonly firebaseAdmin: admin.app.App,
    private readonly xenditService: XenditService,
    private readonly profilesService: ProfilesService,
  ) {}

  async fundJob(userId: string, jobId: string) {
    const firestore = this.firebaseAdmin.firestore();
    const jobRef = firestore.collection('jobs').doc(jobId);
    const jobDoc = await jobRef.get();

    if (!jobDoc.exists) {
      throw new NotFoundException('Job not found');
    }

    const job = jobDoc.data()!;

    // 1. Verify Ownership
    if (job.postedBy !== userId) {
      throw new ForbiddenException('You are not the owner of this job');
    }

    // 2. Check Status
    if (job.paymentStatus === 'funded' || job.paymentStatus === 'paid_out') {
        throw new BadRequestException('Job is already funded or paid');
    }

    // 3. Create Invoice (Using Database Budget)
    const amount = job.budget;
    const description = `Funding for Job: ${job.title}`;
    
    // Fetch user email for invoice (optional but good)
    const userRecord = await this.firebaseAdmin.auth().getUser(userId);
    const email = userRecord.email;

    const invoice = await this.xenditService.createInvoice(jobId, amount, email, description);

    // 4. Update Job with Invoice ID and URL (but status remains pending until webhook)
    await jobRef.update({
        invoiceId: invoice.id,
        invoiceUrl: invoice.invoiceUrl,
        paymentStatus: 'pending_payment',
    });

    return { invoiceUrl: invoice.invoiceUrl };
  }

  async releaseFunds(userId: string, jobId: string) {
    const firestore = this.firebaseAdmin.firestore();
    const jobRef = firestore.collection('jobs').doc(jobId);
    
    const jobDoc = await jobRef.get();
    if (!jobDoc.exists) throw new NotFoundException('Job not found');
    const job = jobDoc.data()!;

    if (job.postedBy !== userId) throw new ForbiddenException('Not owner');
    if (job.paymentStatus !== 'funded') throw new BadRequestException('Job not funded or already paid');
    if (!job.acceptedFreelancerId) throw new BadRequestException('No freelancer accepted');

    const paymentDetails = await this.profilesService.getPaymentDetails(job.acceptedFreelancerId);
    if (!paymentDetails) throw new BadRequestException('Freelancer has no payment details');

    const payout = await this.xenditService.createPayout(jobId, job.budget, paymentDetails);

    await jobRef.update({
        paymentStatus: 'released', 
        payoutId: payout.id,
    });

    return { message: 'Funds release initiated', payoutId: payout.id };
  }
}
