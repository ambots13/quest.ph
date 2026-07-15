import { Injectable, BadRequestException, NotFoundException, Inject } from '@nestjs/common';
import { DisputeDto } from './dto/dispute.dto';
import { JobDto, DisputeStatus, OfferDto } from '../jobs/dto/job.dto';
import * as admin from 'firebase-admin';

@Injectable()
export class DisputesService {
  private readonly firestore: admin.firestore.Firestore;

  constructor(
    @Inject('FIREBASE_ADMIN') private readonly firebaseAdmin: admin.app.App,
  ) {
    this.firestore = this.firebaseAdmin.firestore();
  }

  async triggerDispute(jobId: string, userId: string): Promise<DisputeDto> {
    const jobRef = this.firestore.collection('jobs').doc(jobId);
    const disputeCollectionRef = this.firestore.collection('disputes');

    return this.firestore.runTransaction(async (transaction) => {
      const jobDoc = await transaction.get(jobRef);
      if (!jobDoc.exists) {
        throw new NotFoundException(`Job with ID ${jobId} not found`);
      }
      const job = jobDoc.data() as JobDto;

      if (job.disputeStatus && job.disputeStatus !== DisputeStatus.NONE) {
        throw new BadRequestException('A dispute for this job is already active.');
      }

      // Ensure the user triggering the dispute is either the client (postedBy) or the accepted freelancer
      if (job.postedBy !== userId && job.acceptedFreelancerId !== userId) {
        throw new BadRequestException('Only the client or accepted freelancer can trigger a dispute.');
      }

      const negotiationExpiry = new Date();
      negotiationExpiry.setHours(negotiationExpiry.getHours() + 72); // 72 hours from now

      // Update job document
      const updatedJob: Partial<JobDto> = {
        disputeStatus: DisputeStatus.TRIGGERED,
        disputeTriggeredBy: userId,
        disputeTriggeredAt: new Date(),
        negotiationExpiry: negotiationExpiry,
        fundsLocked: true,
      };
      transaction.update(jobRef, updatedJob);

      // Create new dispute document
      const newDisputeRef = disputeCollectionRef.doc();
      const newDispute: DisputeDto = {
        id: newDisputeRef.id,
        jobId: jobId,
        clientId: job.postedBy, // Map postedBy to clientId
        freelancerId: job.acceptedFreelancerId || '', // Handle potential undefined
        status: DisputeStatus.TRIGGERED,
        triggeredBy: userId,
        triggeredAt: new Date(),
        negotiationExpiry: negotiationExpiry,
        offers: [],
        fundsLocked: true,
        adminFeePercentage: 0.4,
      };
      transaction.set(newDisputeRef, newDispute);

      return newDispute;
    });
  }

  async makeOffer(disputeId: string, userId: string, amount: number): Promise<DisputeDto> {
    const disputeRef = this.firestore.collection('disputes').doc(disputeId);

    return this.firestore.runTransaction(async (transaction) => {
      const disputeDoc = await transaction.get(disputeRef);
      if (!disputeDoc.exists) {
        throw new NotFoundException(`Dispute with ID ${disputeId} not found`);
      }
      const dispute = disputeDoc.data() as DisputeDto;

      if (dispute.status !== DisputeStatus.TRIGGERED && dispute.status !== DisputeStatus.NEGOTIATING) {
        throw new BadRequestException('Offer can only be made for an active dispute in negotiation.');
      }

      if (dispute.clientId !== userId && dispute.freelancerId !== userId) {
        throw new BadRequestException('Only a participant of the dispute can make an offer.');
      }

      // Handle Timestamp vs Date
      const expiry = (dispute.negotiationExpiry as any).toDate ? (dispute.negotiationExpiry as any).toDate() : dispute.negotiationExpiry;
      if (expiry < new Date()) {
        throw new BadRequestException('Negotiation period has expired.');
      }

      if (amount <= 0) {
        throw new BadRequestException('Offer amount must be positive.');
      }

      const newOffer: OfferDto = {
        amount,
        madeBy: userId,
        timestamp: new Date(),
      };

      const updatedOffers = [...(dispute.offers || []), newOffer];

      const updatedDispute: Partial<DisputeDto> = {
        status: DisputeStatus.NEGOTIATING,
        offers: updatedOffers,
        lastOffer: newOffer,
      };
      transaction.update(disputeRef, updatedDispute);

      const jobRef = this.firestore.collection('jobs').doc(dispute.jobId);
      transaction.update(jobRef, { lastOffer: newOffer, disputeStatus: DisputeStatus.NEGOTIATING });

      return { ...dispute, ...updatedDispute };
    });
  }

  async acceptOffer(disputeId: string, userId: string): Promise<DisputeDto> {
    const disputeRef = this.firestore.collection('disputes').doc(disputeId);

    return this.firestore.runTransaction(async (transaction) => {
      const disputeDoc = await transaction.get(disputeRef);
      if (!disputeDoc.exists) {
        throw new NotFoundException(`Dispute with ID ${disputeId} not found`);
      }
      const dispute = disputeDoc.data() as DisputeDto;

      if (dispute.status !== DisputeStatus.NEGOTIATING) {
        throw new BadRequestException('Offer can only be accepted for a dispute in negotiation.');
      }

      if (!dispute.lastOffer) {
        throw new BadRequestException('No offer to accept.');
      }

      if (dispute.lastOffer.madeBy === userId) {
        throw new BadRequestException('Cannot accept your own offer.');
      }
      if (dispute.clientId !== userId && dispute.freelancerId !== userId) {
        throw new BadRequestException('Only a participant of the dispute can accept an offer.');
      }

      const expiry = (dispute.negotiationExpiry as any).toDate ? (dispute.negotiationExpiry as any).toDate() : dispute.negotiationExpiry;
      if (expiry < new Date()) {
        throw new BadRequestException('Negotiation period has expired.');
      }

      const updatedDispute: Partial<DisputeDto> = {
        status: DisputeStatus.RESOLVED,
        resolution: {
          type: 'negotiated',
          outcome: {
            finalAmount: dispute.lastOffer.amount,
            acceptedBy: userId,
          },
        },
        fundsLocked: false,
      };
      transaction.update(disputeRef, updatedDispute);

      const jobRef = this.firestore.collection('jobs').doc(dispute.jobId);
      transaction.update(jobRef, {
        disputeStatus: DisputeStatus.RESOLVED,
        fundsLocked: false,
      });

      return { ...dispute, ...updatedDispute };
    });
  }

  async autoForfeitDisputes(): Promise<void> {
    const now = admin.firestore.Timestamp.now();
    const expiredDisputes = await this.firestore.collection('disputes')
      .where('negotiationExpiry', '<', now)
      .where('status', 'in', [DisputeStatus.TRIGGERED, DisputeStatus.NEGOTIATING])
      .get();

    if (expiredDisputes.empty) {
      console.log('No expired disputes to process.');
      return;
    }

    const batch = this.firestore.batch();
    for (const doc of expiredDisputes.docs) {
      const dispute = doc.data() as DisputeDto;
      const disputeRef = doc.ref;
      const jobRef = this.firestore.collection('jobs').doc(dispute.jobId);

      let winningPartyId: string;

      if (dispute.status === DisputeStatus.TRIGGERED) {
        winningPartyId = dispute.triggeredBy;
      } else if (dispute.status === DisputeStatus.NEGOTIATING && dispute.lastOffer) {
        winningPartyId = dispute.lastOffer.madeBy;
      } else {
        continue;
      }

      const updatedDispute: Partial<DisputeDto> = {
        status: DisputeStatus.RESOLVED,
        resolution: {
          type: 'auto-forfeit',
          outcome: {
            awardedTo: winningPartyId, // Removed 'reason' to match DTO strictly if needed, or update DTO
          },
        },
        fundsLocked: false,
      };
      batch.update(disputeRef, updatedDispute);

      const updatedJob: Partial<JobDto> = {
        disputeStatus: DisputeStatus.RESOLVED,
        fundsLocked: false,
      };
      batch.update(jobRef, updatedJob);

      console.log(`Dispute ${dispute.id} auto-forfeited.`);
    }

    await batch.commit();
    console.log(`Processed ${expiredDisputes.size} expired disputes.`);
  }

  async requestArbitration(disputeId: string, userId: string): Promise<DisputeDto> {
    const disputeRef = this.firestore.collection('disputes').doc(disputeId);

    return this.firestore.runTransaction(async (transaction) => {
      const disputeDoc = await transaction.get(disputeRef);
      if (!disputeDoc.exists) {
        throw new NotFoundException(`Dispute with ID ${disputeId} not found`);
      }
      const dispute = disputeDoc.data() as DisputeDto;

      if (dispute.status === DisputeStatus.RESOLVED || dispute.status === DisputeStatus.ARBITRATION) {
        throw new BadRequestException('Dispute is already resolved or in arbitration.');
      }

      if (dispute.clientId !== userId && dispute.freelancerId !== userId) {
        throw new BadRequestException('Only a participant of the dispute can request arbitration.');
      }

      const expiry = (dispute.negotiationExpiry as any).toDate ? (dispute.negotiationExpiry as any).toDate() : dispute.negotiationExpiry;
      if (expiry > new Date()) {
        throw new BadRequestException('Negotiation period has not yet expired. Please try to negotiate further.');
      }

      const updatedDispute: Partial<DisputeDto> = {
        status: DisputeStatus.ARBITRATION,
      };
      transaction.update(disputeRef, updatedDispute);

      const jobRef = this.firestore.collection('jobs').doc(dispute.jobId);
      transaction.update(jobRef, { disputeStatus: DisputeStatus.ARBITRATION });

      return { ...dispute, ...updatedDispute };
    });
  }

  async resolveArbitration(
    disputeId: string,
    adminId: string,
    winningPartyId: string,
    adminNotes: string,
  ): Promise<DisputeDto> {
    const disputeRef = this.firestore.collection('disputes').doc(disputeId);
    
    return this.firestore.runTransaction(async (transaction) => {
      const disputeDoc = await transaction.get(disputeRef);
      if (!disputeDoc.exists) {
        throw new NotFoundException(`Dispute with ID ${disputeId} not found`);
      }
      const dispute = disputeDoc.data() as DisputeDto;
      const realJobRef = this.firestore.collection('jobs').doc(dispute.jobId);

      if (dispute.status !== DisputeStatus.ARBITRATION) {
        throw new BadRequestException('Dispute is not in arbitration status.');
      }

      if (winningPartyId !== dispute.clientId && winningPartyId !== dispute.freelancerId) {
        throw new BadRequestException('Winning party ID must be either the client or the freelancer.');
      }

      const jobDoc = await transaction.get(realJobRef);
      if (!jobDoc.exists) {
        throw new NotFoundException(`Job with ID ${dispute.jobId} not found.`);
      }
      const job = jobDoc.data() as JobDto;

      const adminFeePercentage = dispute.adminFeePercentage || 0.4;
      const finalPayout = job.budget * (1 - adminFeePercentage);

      const updatedDispute: Partial<DisputeDto> = {
        status: DisputeStatus.RESOLVED,
        resolution: {
          type: 'arbitrated',
          outcome: {
            awardedTo: winningPartyId,
          },
        },
        fundsLocked: false,
        adminNotes: adminNotes,
      };
      transaction.update(disputeRef, updatedDispute);

      const updatedJob: Partial<JobDto> = {
        disputeStatus: DisputeStatus.RESOLVED,
        fundsLocked: false,
      };
      transaction.update(realJobRef, updatedJob);

      return { ...dispute, ...updatedDispute };
    });
  }

  async findAll(status?: DisputeStatus): Promise<DisputeDto[]> {
    let query: admin.firestore.Query = this.firestore.collection('disputes');
    if (status) {
      query = query.where('status', '==', status);
    }
    const snapshot = await query.get();
    return snapshot.docs.map(doc => doc.data() as DisputeDto);
  }
}