import { Injectable, OnModuleInit, Logger, Inject } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import Xendit from 'xendit-node';
import * as admin from 'firebase-admin';

@Injectable()
export class XenditService implements OnModuleInit {
  private readonly logger = new Logger(XenditService.name);
  private xenditClient: Xendit;

  constructor(
    private configService: ConfigService,
    @Inject('FIREBASE_ADMIN') private readonly firebaseAdmin: admin.app.App,
  ) {}

  onModuleInit() {
    const secretKey = this.configService.get<string>('XENDIT_SECRET_KEY');
    if (!secretKey) {
        this.logger.error('XENDIT_SECRET_KEY is not defined!');
        throw new Error('XENDIT_SECRET_KEY is missing');
    }

    this.xenditClient = new Xendit({
        secretKey: secretKey,
    });
    
    this.logger.log('Xendit Client initialized successfully');
  }

  getInvoiceClient() {
    return this.xenditClient.Invoice;
  }

  getPayoutClient() {
    return this.xenditClient.Payout;
  }

  async createInvoice(externalId: string, amount: number, payerEmail?: string, description?: string) {
    try {
      const response = await this.xenditClient.Invoice.createInvoice({
        data: {
            externalId: externalId,
            amount: amount,
            payerEmail: payerEmail,
            description: description,
            invoiceDuration: 86400, // 24 hours
        }
      });
      return response;
    } catch (e) {
      this.logger.error(`Error creating invoice for ${externalId}:`, e);
      throw e;
    }
  }

  async createPayout(externalId: string, amount: number, paymentDetails: any) {
    try {
        // Using Payout V2/V3 structure
        const response = await this.xenditClient.Payout.createPayout({
            idempotencyKey: `payout-${externalId}-${Date.now()}`,
            data: {
                referenceId: `payout-${externalId}`,
                channelCode: paymentDetails.bankCode, 
                channelProperties: {
                    accountNumber: paymentDetails.accountNumber,
                    accountHolderName: paymentDetails.holderName,
                },
                amount: amount,
                currency: 'PHP',
                description: `Payout for Job ${externalId}`,
            }
        });
        return response;
    } catch (e) {
        this.logger.error(`Error creating payout for ${externalId}:`, e);
        throw e;
    }
  }

  async handleInvoicePaid(data: any) {
    const externalId = data.external_id; // This is our jobId
    const status = data.status;

    if (status !== 'PAID') {
        return;
    }

    const firestore = this.firebaseAdmin.firestore();
    const jobRef = firestore.collection('jobs').doc(externalId);

    await firestore.runTransaction(async (transaction) => {
        const jobDoc = await transaction.get(jobRef);
        if (!jobDoc.exists) {
            this.logger.warn(`Job not found for invoice paid: ${externalId}`);
            return;
        }

        const job = jobDoc.data();
        if (job.paymentStatus === 'funded') {
            this.logger.log(`Job ${externalId} already funded. Ignoring.`);
            return;
        }

        transaction.update(jobRef, {
            paymentStatus: 'funded',
            paymentDate: new Date(),
        });
        this.logger.log(`Job ${externalId} marked as FUNDED.`);
    });
  }

  async handlePayoutSucceeded(data: any) {
    const referenceId = data.reference_id; 
    const jobId = referenceId.replace('payout-', '');

    const firestore = this.firebaseAdmin.firestore();
    const jobRef = firestore.collection('jobs').doc(jobId);

    await firestore.runTransaction(async (transaction) => {
        const jobDoc = await transaction.get(jobRef);
        if (!jobDoc.exists) {
             this.logger.warn(`Job not found for payout succeeded: ${jobId}`);
             return;
        }

        const job = jobDoc.data();
        if (job.paymentStatus === 'paid_out') {
             this.logger.log(`Job ${jobId} already paid out. Ignoring.`);
             return;
        }

        transaction.update(jobRef, {
            paymentStatus: 'paid_out',
            payoutCompletedAt: new Date(),
        });
        this.logger.log(`Job ${jobId} marked as PAID_OUT.`);
    });
  }

  async handlePayoutFailed(data: any) {
    const referenceId = data.reference_id;
    const jobId = referenceId.replace('payout-', '');
    const failureCode = data.failure_code;

    const firestore = this.firebaseAdmin.firestore();
    const jobRef = firestore.collection('jobs').doc(jobId);

    await jobRef.update({
        paymentStatus: 'payment_failed',
        payoutFailureReason: failureCode,
    });
    this.logger.warn(`Job ${jobId} payout FAILED: ${failureCode}`);
  }
}