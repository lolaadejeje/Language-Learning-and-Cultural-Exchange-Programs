;; Language Learning and Cultural Exchange Programs - Payment and Coordination Contract
;; Handles payments, escrow services, refunds, and financial coordination

;; Error constants
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-INVALID-INPUT (err u101))
(define-constant ERR-USER-NOT-FOUND (err u102))
(define-constant ERR-PAYMENT-NOT-FOUND (err u103))
(define-constant ERR-INSUFFICIENT-FUNDS (err u104))
(define-constant ERR-ALREADY-EXISTS (err u105))
(define-constant ERR-INVALID-STATUS (err u107))
(define-constant ERR-REFUND-EXPIRED (err u108))
(define-constant ERR-ESCROW-LOCKED (err u109))

;; Contract owner
(define-constant CONTRACT-OWNER tx-sender)

;; Payment types
(define-constant PAYMENT-TYPE-PROGRAM-FEE u1)
(define-constant PAYMENT-TYPE-HOMESTAY u2)
(define-constant PAYMENT-TYPE-TEACHING u3)
(define-constant PAYMENT-TYPE-MATERIALS u4)
(define-constant PAYMENT-TYPE-INSURANCE u5)
(define-constant PAYMENT-TYPE-VISA u6)

;; Payment status
(define-constant PAYMENT-STATUS-PENDING u1)
(define-constant PAYMENT-STATUS-COMPLETED u2)
(define-constant PAYMENT-STATUS-FAILED u3)
(define-constant PAYMENT-STATUS-REFUNDED u4)
(define-constant PAYMENT-STATUS-DISPUTED u5)

;; Escrow status
(define-constant ESCROW-STATUS-LOCKED u1)
(define-constant ESCROW-STATUS-RELEASED u2)
(define-constant ESCROW-STATUS-DISPUTED u3)
(define-constant ESCROW-STATUS-REFUNDED u4)

;; Refund reasons
(define-constant REFUND-REASON-CANCELLATION u1)
(define-constant REFUND-REASON-NO-MATCH u2)
(define-constant REFUND-REASON-PROGRAM-CANCELLED u3)
(define-constant REFUND-REASON-VISA-DENIED u4)
(define-constant REFUND-REASON-DISPUTE u5)

;; Scholarship types
(define-constant SCHOLARSHIP-TYPE-MERIT u1)
(define-constant SCHOLARSHIP-TYPE-NEED u2)
(define-constant SCHOLARSHIP-TYPE-CULTURAL u3)
(define-constant SCHOLARSHIP-TYPE-ACADEMIC u4)

;; Data structures
(define-map payments
  { payment-id: uint }
  {
    payer: principal,
    recipient: principal,
    payment-type: uint,
    amount: uint,
    currency: (string-ascii 10),
    program-id: (optional uint),
    description: (string-ascii 200),
    status: uint,
    transaction-hash: (optional (string-ascii 64)),
    created-at: uint,
    completed-at: (optional uint),
    refunded-at: (optional uint)
  }
)

(define-map escrow-accounts
  { escrow-id: uint }
  {
    depositor: principal,
    beneficiary: principal,
    amount: uint,
    currency: (string-ascii 10),
    program-id: uint,
    release-conditions: (string-ascii 300),
    status: uint,
    locked-until: uint,
    created-at: uint,
    released-at: (optional uint),
    dispute-raised-at: (optional uint)
  }
)

(define-map program-pricing
  { program-id: uint }
  {
    base-cost: uint,
    currency: (string-ascii 10),
    homestay-cost-per-night: uint,
    teaching-cost-per-hour: uint,
    materials-cost: uint,
    insurance-cost: uint,
    visa-assistance-cost: uint,
    processing-fee-percentage: uint,
    cancellation-fee: uint,
    refund-policy-days: uint,
    early-bird-discount: uint,
    group-discount-threshold: uint,
    group-discount-percentage: uint
  }
)

(define-map payment-schedules
  { schedule-id: uint }
  {
    payer: principal,
    program-id: uint,
    total-amount: uint,
    currency: (string-ascii 10),
    installments: uint,
    installment-amount: uint,
    next-payment-due: uint,
    payments-completed: uint,
    status: uint,
    created-at: uint
  }
)

(define-map refund-requests
  { refund-id: uint }
  {
    requester: principal,
    payment-id: uint,
    reason: uint,
    amount-requested: uint,
    justification: (string-ascii 500),
    status: uint,
    approved-amount: (optional uint),
    processed-by: (optional principal),
    requested-at: uint,
    processed-at: (optional uint)
  }
)

(define-map scholarships
  { scholarship-id: uint }
  {
    recipient: principal,
    scholarship-type: uint,
    program-id: uint,
    amount: uint,
    percentage-covered: uint,
    sponsor: (optional principal),
    criteria-met: (string-ascii 300),
    status: uint,
    awarded-at: uint,
    expires-at: uint
  }
)

(define-map financial-aid-applications
  { application-id: uint }
  {
    applicant: principal,
    program-id: uint,
    requested-amount: uint,
    household-income: uint,
    family-size: uint,
    financial-hardship: (string-ascii 500),
    supporting-documents: (list 5 (string-ascii 100)),
    status: uint,
    reviewed-by: (optional principal),
    applied-at: uint,
    reviewed-at: (optional uint)
  }
)

(define-map dispute-cases
  { dispute-id: uint }
  {
    complainant: principal,
    respondent: principal,
    payment-id: (optional uint),
    escrow-id: (optional uint),
    dispute-type: (string-ascii 50),
    description: (string-ascii 1000),
    evidence: (list 5 (string-ascii 100)),
    status: uint,
    mediator: (optional principal),
    resolution: (optional (string-ascii 500)),
    created-at: uint,
    resolved-at: (optional uint)
  }
)

;; Data variables
(define-data-var next-payment-id uint u1)
(define-data-var next-escrow-id uint u1)
(define-data-var next-schedule-id uint u1)
(define-data-var next-refund-id uint u1)
(define-data-var next-scholarship-id uint u1)
(define-data-var next-aid-application-id uint u1)
(define-data-var next-dispute-id uint u1)
(define-data-var total-payments uint u0)
(define-data-var total-volume uint u0)
(define-data-var platform-fee-rate uint u250) ;; 2.5%
(define-data-var scholarship-fund-balance uint u0)

;; Read-only functions
(define-read-only (get-payment (payment-id uint))
  (map-get? payments { payment-id: payment-id })
)

(define-read-only (get-escrow-account (escrow-id uint))
  (map-get? escrow-accounts { escrow-id: escrow-id })
)

(define-read-only (get-program-pricing (program-id uint))
  (map-get? program-pricing { program-id: program-id })
)

(define-read-only (get-payment-schedule (schedule-id uint))
  (map-get? payment-schedules { schedule-id: schedule-id })
)

(define-read-only (get-refund-request (refund-id uint))
  (map-get? refund-requests { refund-id: refund-id })
)

(define-read-only (get-scholarship (scholarship-id uint))
  (map-get? scholarships { scholarship-id: scholarship-id })
)

(define-read-only (get-financial-aid-application (application-id uint))
  (map-get? financial-aid-applications { application-id: application-id })
)

(define-read-only (get-dispute-case (dispute-id uint))
  (map-get? dispute-cases { dispute-id: dispute-id })
)

(define-read-only (get-total-payments)
  (var-get total-payments)
)

(define-read-only (get-total-volume)
  (var-get total-volume)
)

(define-read-only (get-platform-fee-rate)
  (var-get platform-fee-rate)
)

(define-read-only (get-scholarship-fund-balance)
  (var-get scholarship-fund-balance)
)

(define-read-only (calculate-program-total-cost
  (program-id uint)
  (duration-weeks uint)
  (teaching-hours uint)
  (includes-homestay bool)
  (includes-materials bool)
  (includes-insurance bool)
  (includes-visa-assistance bool)
)
  (match (get-program-pricing program-id)
    pricing-data
      (let
        (
          (base-cost (get base-cost pricing-data))
          (homestay-cost (if includes-homestay
            (* (get homestay-cost-per-night pricing-data) (* duration-weeks u7))
            u0
          ))
          (teaching-cost (* (get teaching-cost-per-hour pricing-data) teaching-hours))
          (materials-cost (if includes-materials (get materials-cost pricing-data) u0))
          (insurance-cost (if includes-insurance (get insurance-cost pricing-data) u0))
          (visa-cost (if includes-visa-assistance (get visa-assistance-cost pricing-data) u0))
          (subtotal (+ base-cost homestay-cost teaching-cost materials-cost insurance-cost visa-cost))
          (processing-fee (/ (* subtotal (get processing-fee-percentage pricing-data)) u10000))
        )
        (+ subtotal processing-fee)
      )
    u0
  )
)

(define-read-only (calculate-refund-amount
  (payment-id uint)
  (cancellation-date uint)
)
  (match (get-payment payment-id)
    payment-data
      (let
        (
          (amount (get amount payment-data))
          (payment-date (get created-at payment-data))
          (days-since-payment (/ (- cancellation-date payment-date) u86400))
        )
        ;; Simple refund calculation - 100% if within 7 days, 50% if within 30 days, 0% after
        (if (<= days-since-payment u7)
          amount
          (if (<= days-since-payment u30)
            (/ amount u2)
            u0
          )
        )
      )
    u0
  )
)

(define-read-only (is-payment-refundable (payment-id uint))
  (match (get-payment payment-id)
    payment-data
      (and
        (is-eq (get status payment-data) PAYMENT-STATUS-COMPLETED)
        (is-none (get refunded-at payment-data))
      )
    false
  )
)

;; Public functions
(define-public (create-payment
  (recipient principal)
  (payment-type uint)
  (amount uint)
  (currency (string-ascii 10))
  (program-id (optional uint))
  (description (string-ascii 200))
)
  (let
    (
      (payment-id (var-get next-payment-id))
      (payer tx-sender)
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    ;; Validate input
    (asserts! (and (>= payment-type u1) (<= payment-type u6)) ERR-INVALID-INPUT)
    (asserts! (> amount u0) ERR-INVALID-INPUT)
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)
    (asserts! (not (is-eq payer recipient)) ERR-INVALID-INPUT)

    ;; Create payment record
    (map-set payments
      { payment-id: payment-id }
      {
        payer: payer,
        recipient: recipient,
        payment-type: payment-type,
        amount: amount,
        currency: currency,
        program-id: program-id,
        description: description,
        status: PAYMENT-STATUS-PENDING,
        transaction-hash: none,
        created-at: current-time,
        completed-at: none,
        refunded-at: none
      }
    )

    ;; Update counters
    (var-set next-payment-id (+ payment-id u1))
    (var-set total-payments (+ (var-get total-payments) u1))

    (ok payment-id)
  )
)

(define-public (complete-payment
  (payment-id uint)
  (transaction-hash (string-ascii 64))
)
  (let
    (
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (payment-data (unwrap! (get-payment payment-id) ERR-PAYMENT-NOT-FOUND))
    )
    ;; Only payer or contract owner can complete payment
    (asserts! (or
      (is-eq tx-sender (get payer payment-data))
      (is-eq tx-sender CONTRACT-OWNER)
    ) ERR-NOT-AUTHORIZED)

    ;; Validate payment status
    (asserts! (is-eq (get status payment-data) PAYMENT-STATUS-PENDING) ERR-INVALID-STATUS)

    ;; Update payment status
    (map-set payments
      { payment-id: payment-id }
      (merge payment-data {
        status: PAYMENT-STATUS-COMPLETED,
        transaction-hash: (some transaction-hash),
        completed-at: (some current-time)
      })
    )

    ;; Update total volume
    (var-set total-volume (+ (var-get total-volume) (get amount payment-data)))

    (ok true)
  )
)

(define-public (create-escrow
  (beneficiary principal)
  (amount uint)
  (currency (string-ascii 10))
  (program-id uint)
  (release-conditions (string-ascii 300))
  (lock-duration-days uint)
)
  (let
    (
      (escrow-id (var-get next-escrow-id))
      (depositor tx-sender)
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (locked-until (+ current-time (* lock-duration-days u86400)))
    )
    ;; Validate input
    (asserts! (> amount u0) ERR-INVALID-INPUT)
    (asserts! (> lock-duration-days u0) ERR-INVALID-INPUT)
    (asserts! (> (len release-conditions) u0) ERR-INVALID-INPUT)
    (asserts! (not (is-eq depositor beneficiary)) ERR-INVALID-INPUT)

    ;; Create escrow account
    (map-set escrow-accounts
      { escrow-id: escrow-id }
      {
        depositor: depositor,
        beneficiary: beneficiary,
        amount: amount,
        currency: currency,
        program-id: program-id,
        release-conditions: release-conditions,
        status: ESCROW-STATUS-LOCKED,
        locked-until: locked-until,
        created-at: current-time,
        released-at: none,
        dispute-raised-at: none
      }
    )

    ;; Update counter
    (var-set next-escrow-id (+ escrow-id u1))

    (ok escrow-id)
  )
)

(define-public (release-escrow (escrow-id uint))
  (let
    (
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (escrow-data (unwrap! (get-escrow-account escrow-id) ERR-PAYMENT-NOT-FOUND))
    )
    ;; Only depositor or contract owner can release escrow
    (asserts! (or
      (is-eq tx-sender (get depositor escrow-data))
      (is-eq tx-sender CONTRACT-OWNER)
    ) ERR-NOT-AUTHORIZED)

    ;; Validate escrow status and timing
    (asserts! (is-eq (get status escrow-data) ESCROW-STATUS-LOCKED) ERR-INVALID-STATUS)
    (asserts! (>= current-time (get locked-until escrow-data)) ERR-ESCROW-LOCKED)

    ;; Release escrow
    (map-set escrow-accounts
      { escrow-id: escrow-id }
      (merge escrow-data {
        status: ESCROW-STATUS-RELEASED,
        released-at: (some current-time)
      })
    )

    (ok true)
  )
)

(define-public (set-program-pricing
  (program-id uint)
  (base-cost uint)
  (currency (string-ascii 10))
  (homestay-cost-per-night uint)
  (teaching-cost-per-hour uint)
  (materials-cost uint)
  (insurance-cost uint)
  (visa-assistance-cost uint)
  (processing-fee-percentage uint)
  (cancellation-fee uint)
  (refund-policy-days uint)
)
  (let
    (
      (setter tx-sender)
    )
    ;; Only contract owner can set pricing
    (asserts! (is-eq setter CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    ;; Validate input
    (asserts! (> base-cost u0) ERR-INVALID-INPUT)
    (asserts! (<= processing-fee-percentage u1000) ERR-INVALID-INPUT) ;; Max 10%

    ;; Set pricing
    (map-set program-pricing
      { program-id: program-id }
      {
        base-cost: base-cost,
        currency: currency,
        homestay-cost-per-night: homestay-cost-per-night,
        teaching-cost-per-hour: teaching-cost-per-hour,
        materials-cost: materials-cost,
        insurance-cost: insurance-cost,
        visa-assistance-cost: visa-assistance-cost,
        processing-fee-percentage: processing-fee-percentage,
        cancellation-fee: cancellation-fee,
        refund-policy-days: refund-policy-days,
        early-bird-discount: u0,
        group-discount-threshold: u5,
        group-discount-percentage: u10
      }
    )

    (ok true)
  )
)

(define-public (create-payment-schedule
  (program-id uint)
  (total-amount uint)
  (currency (string-ascii 10))
  (installments uint)
  (first-payment-due uint)
)
  (let
    (
      (schedule-id (var-get next-schedule-id))
      (payer tx-sender)
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (installment-amount (/ total-amount installments))
    )
    ;; Validate input
    (asserts! (> total-amount u0) ERR-INVALID-INPUT)
    (asserts! (and (>= installments u2) (<= installments u12)) ERR-INVALID-INPUT)
    (asserts! (> first-payment-due current-time) ERR-INVALID-INPUT)

    ;; Create payment schedule
    (map-set payment-schedules
      { schedule-id: schedule-id }
      {
        payer: payer,
        program-id: program-id,
        total-amount: total-amount,
        currency: currency,
        installments: installments,
        installment-amount: installment-amount,
        next-payment-due: first-payment-due,
        payments-completed: u0,
        status: u1, ;; Active
        created-at: current-time
      }
    )

    ;; Update counter
    (var-set next-schedule-id (+ schedule-id u1))

    (ok schedule-id)
  )
)

(define-public (request-refund
  (payment-id uint)
  (reason uint)
  (amount-requested uint)
  (justification (string-ascii 500))
)
  (let
    (
      (refund-id (var-get next-refund-id))
      (requester tx-sender)
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (payment-data (unwrap! (get-payment payment-id) ERR-PAYMENT-NOT-FOUND))
    )
    ;; Validate requester is the payer
    (asserts! (is-eq requester (get payer payment-data)) ERR-NOT-AUTHORIZED)

    ;; Validate payment is refundable
    (asserts! (is-payment-refundable payment-id) ERR-INVALID-STATUS)

    ;; Validate input
    (asserts! (and (>= reason u1) (<= reason u5)) ERR-INVALID-INPUT)
    (asserts! (and (> amount-requested u0) (<= amount-requested (get amount payment-data))) ERR-INVALID-INPUT)
    (asserts! (> (len justification) u0) ERR-INVALID-INPUT)

    ;; Create refund request
    (map-set refund-requests
      { refund-id: refund-id }
      {
        requester: requester,
        payment-id: payment-id,
        reason: reason,
        amount-requested: amount-requested,
        justification: justification,
        status: u1, ;; Pending
        approved-amount: none,
        processed-by: none,
        requested-at: current-time,
        processed-at: none
      }
    )

    ;; Update counter
    (var-set next-refund-id (+ refund-id u1))

    (ok refund-id)
  )
)

(define-public (award-scholarship
  (recipient principal)
  (scholarship-type uint)
  (program-id uint)
  (amount uint)
  (percentage-covered uint)
  (sponsor (optional principal))
  (criteria-met (string-ascii 300))
  (expires-at uint)
)
  (let
    (
      (scholarship-id (var-get next-scholarship-id))
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    ;; Only contract owner can award scholarships
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    ;; Validate input
    (asserts! (and (>= scholarship-type u1) (<= scholarship-type u4)) ERR-INVALID-INPUT)
    (asserts! (> amount u0) ERR-INVALID-INPUT)
    (asserts! (and (> percentage-covered u0) (<= percentage-covered u100)) ERR-INVALID-INPUT)
    (asserts! (> expires-at current-time) ERR-INVALID-INPUT)

    ;; Create scholarship
    (map-set scholarships
      { scholarship-id: scholarship-id }
      {
        recipient: recipient,
        scholarship-type: scholarship-type,
        program-id: program-id,
        amount: amount,
        percentage-covered: percentage-covered,
        sponsor: sponsor,
        criteria-met: criteria-met,
        status: u1, ;; Active
        awarded-at: current-time,
        expires-at: expires-at
      }
    )

    ;; Update scholarship fund balance
    (var-set scholarship-fund-balance (- (var-get scholarship-fund-balance) amount))

    ;; Update counter
    (var-set next-scholarship-id (+ scholarship-id u1))

    (ok scholarship-id)
  )
)

(define-public (apply-for-financial-aid
  (program-id uint)
  (requested-amount uint)
  (household-income uint)
  (family-size uint)
  (financial-hardship (string-ascii 500))
  (supporting-documents (list 5 (string-ascii 100)))
)
  (let
    (
      (application-id (var-get next-aid-application-id))
      (applicant tx-sender)
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    ;; Validate input
    (asserts! (> requested-amount u0) ERR-INVALID-INPUT)
    (asserts! (> family-size u0) ERR-INVALID-INPUT)
    (asserts! (> (len financial-hardship) u0) ERR-INVALID-INPUT)

    ;; Create financial aid application
    (map-set financial-aid-applications
      { application-id: application-id }
      {
        applicant: applicant,
        program-id: program-id,
        requested-amount: requested-amount,
        household-income: household-income,
        family-size: family-size,
        financial-hardship: financial-hardship,
        supporting-documents: supporting-documents,
        status: u1, ;; Pending
        reviewed-by: none,
        applied-at: current-time,
        reviewed-at: none
      }
    )

    ;; Update counter
    (var-set next-aid-application-id (+ application-id u1))

    (ok application-id)
  )
)

(define-public (create-dispute
  (respondent principal)
  (payment-id (optional uint))
  (escrow-id (optional uint))
  (dispute-type (string-ascii 50))
  (description (string-ascii 1000))
  (evidence (list 5 (string-ascii 100)))
)
  (let
    (
      (dispute-id (var-get next-dispute-id))
      (complainant tx-sender)
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
    )
    ;; Validate input
    (asserts! (not (is-eq complainant respondent)) ERR-INVALID-INPUT)
    (asserts! (> (len dispute-type) u0) ERR-INVALID-INPUT)
    (asserts! (> (len description) u0) ERR-INVALID-INPUT)
    (asserts! (or (is-some payment-id) (is-some escrow-id)) ERR-INVALID-INPUT)

    ;; Create dispute case
    (map-set dispute-cases
      { dispute-id: dispute-id }
      {
        complainant: complainant,
        respondent: respondent,
        payment-id: payment-id,
        escrow-id: escrow-id,
        dispute-type: dispute-type,
        description: description,
        evidence: evidence,
        status: u1, ;; Open
        mediator: none,
        resolution: none,
        created-at: current-time,
        resolved-at: none
      }
    )

    ;; Update counter
    (var-set next-dispute-id (+ dispute-id u1))

    (ok dispute-id)
  )
)

(define-public (process-refund (refund-id uint) (approved-amount uint))
  (let
    (
      (current-time (unwrap-panic (get-block-info? time (- block-height u1))))
      (refund-data (unwrap! (get-refund-request refund-id) ERR-PAYMENT-NOT-FOUND))
      (payment-data (unwrap! (get-payment (get payment-id refund-data)) ERR-PAYMENT-NOT-FOUND))
    )
    ;; Only contract owner can process refunds
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

    ;; Validate refund status
    (asserts! (is-eq (get status refund-data) u1) ERR-INVALID-STATUS) ;; Pending
    (asserts! (<= approved-amount (get amount-requested refund-data)) ERR-INVALID-INPUT)

    ;; Update refund request
    (map-set refund-requests
      { refund-id: refund-id }
      (merge refund-data {
        status: u2, ;; Approved
        approved-amount: (some approved-amount),
        processed-by: (some tx-sender),
        processed-at: (some current-time)
      })
    )

    ;; Update original payment
    (map-set payments
      { payment-id: (get payment-id refund-data) }
      (merge payment-data {
        status: PAYMENT-STATUS-REFUNDED,
        refunded-at: (some current-time)
      })
    )

    (ok true)
  )
)

(define-public (contribute-to-scholarship-fund (amount uint))
  (let
    (
      (contributor tx-sender)
    )
    ;; Validate input
    (asserts! (> amount u0) ERR-INVALID-INPUT)

    ;; Update scholarship fund balance
    (var-set scholarship-fund-balance (+ (var-get scholarship-fund-balance) amount))

    (ok true)
  )
)
