### Xendit Escrow Flow (Secured & Hardened)

#### 1. Funding the Job (Client)
*   **Trigger:** Client clicks "Fund Job" on Job Details.
*   **Flow:**
    1.  **Frontend** --(POST /payments/fund { `jobId` })--> **Backend**
        *   *Security Check:* Backend verifies request is authenticated.
        *   *Validation:* Backend fetches `Job` from Firestore. Verifies `request.user.uid` matches `job.clientId`.
        *   *Validation:* Backend uses `job.budget` from the database (ignores any amount sent by client).
    2.  **Backend** --(Create Invoice)--> **Xendit API**
        *   *Payload:* `external_id` = `jobId`, `amount` = `job.budget`.
    3.  **Xendit API** --(Invoice URL)--> **Backend** --(Invoice URL)--> **Frontend**
    4.  **Frontend** --(Launches URL)--> **Client pays on Xendit Page**
    5.  **Xendit** --(Webhook: `invoice.paid`)--> **Backend**
        *   *Security Check:* Backend verifies `x-callback-token` header matches stored Xendit Verification Token.
        *   *Idempotency:* Backend checks if Job status is already `funded`. If yes, returns 200 OK immediately to stop retries.
    6.  **Backend** updates Job status to `funded` in **Firestore**.
    7.  **Frontend** (listening to Firestore) updates UI to "Funded".

#### 2. Completing the Job (Freelancer)
*   **Trigger:** Freelancer completes work.
*   **Pre-requisite:** Freelancer must have saved "Payment Details" (Bank/E-wallet) in their Profile.
*   **Flow:**
    1.  **Freelancer** marks job as completed in UI.
    2.  **Frontend** --(Update Job)--> **Backend**
    3.  **Backend** verifies Freelancer has valid payout details saved.
    4.  **Client** is notified/sees status "Reviewing".

#### 3. Releasing Funds (Client)
*   **Trigger:** Client clicks "Approve & Release Funds".
*   **Flow:**
    1.  **Frontend** --(POST /payments/release { `jobId` })--> **Backend**
        *   *Security Check:* Backend verifies `request.user.uid` matches `job.clientId`.
        *   *Logic:* Backend fetches Freelancer's saved payment destination.
    2.  **Backend** --(Create Payout)--> **Xendit API**
        *   *Consistency:* Payout amount = `job.budget` (minus platform fees, if any).
    3.  **Xendit API** --(Payout Pending)--> **Backend**
        *   *State:* Backend updates Job to `release_pending`.
    4.  **Xendit** --(Webhook: `payout.succeeded`)--> **Backend**
        *   *Security:* Verify webhook token.
    5.  **Backend** updates Job status to `paid_out` in **Firestore** using a **Transaction**.
    6.  **Frontend** updates UI to "Paid".

#### 4. Handling Failures (System Edge Cases)
*   **Payout Failed:**
    *   **Trigger:** Xendit Webhook `payout.failed`.
    *   **Action:** Backend updates Job status to `payment_failed`. Notifies Freelancer to fix bank details. Client/Admin can retry release.

#### 5. Gamified Dispute Resolution (The "MAD" Protocol)
*   **Goal:** Force users to settle without Admin intervention via Game Theory.
*   **Phase A: The Trigger**
    *   **Condition:** Client refuses to release, or Freelancer refuses to cancel.
    *   **Action:** User clicks "Raise Dispute".
    *   **System:** Job status -> `dispute_negotiation`. Funds are **LOCKED**.
    *   **Snapshot:** Chat logs and file versions are preserved.
    *   **Timer:** 72-Hour "Negotiation Window" begins.

*   **Phase B: The Negotiation Room (72 Hours)**
    *   **Interface:** Users see a "Settlement Slider".
    *   **Action:**
        *   Client proposes: "I release 60%, I keep 40%".
        *   Freelancer: Accepts OR Counters ("No, 80/20").
    *   **Resolution:** If both agree, funds move instantly (Status -> `resolved_settled`). **No Admin Fee.**
    *   **Ghost Protocol:** If one party does *not* respond/log in within 72h, they **auto-forfeit** 100% of the claim.

*   **Phase C: The "Nuclear Option" (Arbitration)**
    *   **Condition:** 72 Hours expired. No agreement.
    *   **New Action:** "Request Admin Verdict" button appears.
    *   **The Cost (The Deterrent):** Warning displayed: *"Admin Intervention incurs a 40% Fee deducted from the total budget."*
    *   **Scenario:**
        *   Project Budget: $1,000.
        *   Admin Verdict: "Client is right."
        *   Payout: Client gets $600. Admin (Platform) keeps $400. Freelancer gets $0.
        *   *Result:* Users are mathematically incentivized to settle for *anything* better than the -40% hit in Phase B.

**Summary:**
`Client funds -> Work Done -> Review -> (Happy Path: Release) OR (Dispute Path: Negotiation Room -> Auto-Settlement OR Admin Nuclear Option).`