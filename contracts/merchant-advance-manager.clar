;; Merchant Advance Manager Smart Contract
;; Manages merchant cash advances based on credit card receivables with daily repayment processing

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-status (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-insufficient-volume (err u105))
(define-constant err-already-active (err u106))
(define-constant err-payment-failed (err u107))
(define-constant err-advance-completed (err u108))

;; Data Variables
(define-data-var advance-nonce uint u0)
(define-data-var payment-nonce uint u0)

;; Advance Status Constants
(define-constant status-pending u0)
(define-constant status-approved u1)
(define-constant status-active u2)
(define-constant status-completed u3)
(define-constant status-defaulted u4)
(define-constant status-rejected u5)

;; Risk Level Constants
(define-constant risk-low u0)
(define-constant risk-medium u1)
(define-constant risk-high u2)

;; Data Maps

;; Merchant Profiles
(define-map merchant-profiles
  { merchant: principal }
  {
    business-name: (string-ascii 200),
    months-in-business: uint,
    average-monthly-volume: uint,
    processor-name: (string-ascii 100),
    risk-score: uint,
    active-advance: (optional uint),
    total-advances-taken: uint,
    total-repaid: uint,
    registration-date: uint
  }
)

;; Cash Advance Records
(define-map cash-advances
  { advance-id: uint }
  {
    merchant: principal,
    advance-amount: uint,
    purchase-amount: uint,
    factor-rate: uint,
    holdback-percentage: uint,
    approved-date: uint,
    funded-date: (optional uint),
    completion-date: (optional uint),
    status: uint,
    total-collected: uint,
    remaining-balance: uint,
    daily-average-sales: uint
  }
)

;; Daily Payment Records
(define-map daily-payments
  { payment-id: uint }
  {
    advance-id: uint,
    merchant: principal,
    payment-date: uint,
    daily-sales: uint,
    holdback-amount: uint,
    remaining-after-payment: uint
  }
)

;; Credit Card Volume History
(define-map volume-history
  { merchant: principal, month: uint }
  {
    total-volume: uint,
    transaction-count: uint,
    average-ticket: uint
  }
)

;; Merchant Advances Index
(define-map merchant-advances
  { merchant: principal }
  { advance-ids: (list 50 uint) }
)

;; Advance Payments Index
(define-map advance-payments
  { advance-id: uint }
  { payment-ids: (list 365 uint) }
)

;; Read-only functions

(define-read-only (get-merchant-profile (merchant principal))
  (map-get? merchant-profiles { merchant: merchant })
)

(define-read-only (get-cash-advance (advance-id uint))
  (map-get? cash-advances { advance-id: advance-id })
)

(define-read-only (get-daily-payment (payment-id uint))
  (map-get? daily-payments { payment-id: payment-id })
)

(define-read-only (get-volume-history (merchant principal) (month uint))
  (map-get? volume-history { merchant: merchant, month: month })
)

(define-read-only (get-merchant-advances (merchant principal))
  (default-to
    { advance-ids: (list) }
    (map-get? merchant-advances { merchant: merchant })
  )
)

(define-read-only (get-advance-payments (advance-id uint))
  (default-to
    { payment-ids: (list) }
    (map-get? advance-payments { advance-id: advance-id })
  )
)

(define-read-only (get-advance-nonce)
  (var-get advance-nonce)
)

(define-read-only (get-payment-nonce)
  (var-get payment-nonce)
)

(define-read-only (calculate-repayment-progress (advance-id uint))
  (let
    (
      (advance (unwrap! (get-cash-advance advance-id) (err err-not-found)))
    )
    (ok {
      total-collected: (get total-collected advance),
      remaining-balance: (get remaining-balance advance),
      purchase-amount: (get purchase-amount advance),
      percentage-complete: (/ (* (get total-collected advance) u100) (get purchase-amount advance))
    })
  )
)

;; Public functions

;; Register merchant profile
(define-public (register-merchant
  (business-name (string-ascii 200))
  (months-in-business uint)
  (average-monthly-volume uint)
  (processor-name (string-ascii 100))
  (risk-score uint))
  (begin
    (asserts! (> months-in-business u0) err-invalid-input)
    (asserts! (> average-monthly-volume u0) err-invalid-input)
    (asserts! (<= risk-score risk-high) err-invalid-input)
    
    (map-set merchant-profiles
      { merchant: tx-sender }
      {
        business-name: business-name,
        months-in-business: months-in-business,
        average-monthly-volume: average-monthly-volume,
        processor-name: processor-name,
        risk-score: risk-score,
        active-advance: none,
        total-advances-taken: u0,
        total-repaid: u0,
        registration-date: stacks-block-height
      }
    )
    (ok true)
  )
)

;; Record credit card volume
(define-public (record-volume
  (merchant principal)
  (month uint)
  (total-volume uint)
  (transaction-count uint))
  (let
    (
      (average-ticket (/ total-volume transaction-count))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> total-volume u0) err-invalid-input)
    (asserts! (> transaction-count u0) err-invalid-input)
    
    (map-set volume-history
      { merchant: merchant, month: month }
      {
        total-volume: total-volume,
        transaction-count: transaction-count,
        average-ticket: average-ticket
      }
    )
    (ok true)
  )
)

;; Apply for cash advance
(define-public (apply-for-advance
  (advance-amount uint)
  (factor-rate uint)
  (holdback-percentage uint))
  (let
    (
      (merchant-profile (unwrap! (get-merchant-profile tx-sender) err-not-found))
      (new-advance-id (+ (var-get advance-nonce) u1))
      (purchase-amount (/ (* advance-amount factor-rate) u100))
      (current-advances (get advance-ids (get-merchant-advances tx-sender)))
    )
    (asserts! (is-none (get active-advance merchant-profile)) err-already-active)
    (asserts! (> advance-amount u0) err-invalid-input)
    (asserts! (and (>= factor-rate u110) (<= factor-rate u140)) err-invalid-input)
    (asserts! (and (>= holdback-percentage u10) (<= holdback-percentage u20)) err-invalid-input)
    
    ;; Create advance record
    (map-set cash-advances
      { advance-id: new-advance-id }
      {
        merchant: tx-sender,
        advance-amount: advance-amount,
        purchase-amount: purchase-amount,
        factor-rate: factor-rate,
        holdback-percentage: holdback-percentage,
        approved-date: stacks-block-height,
        funded-date: none,
        completion-date: none,
        status: status-pending,
        total-collected: u0,
        remaining-balance: purchase-amount,
        daily-average-sales: (/ (get average-monthly-volume merchant-profile) u30)
      }
    )
    
    ;; Update merchant advances index
    (map-set merchant-advances
      { merchant: tx-sender }
      { advance-ids: (unwrap! (as-max-len? (append current-advances new-advance-id) u50) err-invalid-input) }
    )
    
    (var-set advance-nonce new-advance-id)
    (ok new-advance-id)
  )
)

;; Approve advance (owner only)
(define-public (approve-advance (advance-id uint))
  (let
    (
      (advance (unwrap! (get-cash-advance advance-id) err-not-found))
      (merchant-profile (unwrap! (get-merchant-profile (get merchant advance)) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status advance) status-pending) err-invalid-status)
    
    ;; Update advance status
    (map-set cash-advances
      { advance-id: advance-id }
      (merge advance {
        status: status-approved,
        funded-date: (some stacks-block-height)
      })
    )
    
    ;; Update merchant profile
    (map-set merchant-profiles
      { merchant: (get merchant advance) }
      (merge merchant-profile {
        active-advance: (some advance-id),
        total-advances-taken: (+ (get total-advances-taken merchant-profile) u1)
      })
    )
    
    (ok true)
  )
)

;; Activate advance
(define-public (activate-advance (advance-id uint))
  (let
    (
      (advance (unwrap! (get-cash-advance advance-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status advance) status-approved) err-invalid-status)
    
    (map-set cash-advances
      { advance-id: advance-id }
      (merge advance { status: status-active })
    )
    (ok true)
  )
)

;; Process daily repayment
(define-public (process-daily-repayment
  (advance-id uint)
  (daily-sales uint))
  (let
    (
      (advance (unwrap! (get-cash-advance advance-id) err-not-found))
      (new-payment-id (+ (var-get payment-nonce) u1))
      (holdback-amount (/ (* daily-sales (get holdback-percentage advance)) u100))
      (new-total-collected (+ (get total-collected advance) holdback-amount))
      (new-remaining-balance (- (get remaining-balance advance) holdback-amount))
      (current-payments (get payment-ids (get-advance-payments advance-id)))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status advance) status-active) err-invalid-status)
    (asserts! (> (get remaining-balance advance) u0) err-advance-completed)
    
    ;; Create payment record
    (map-set daily-payments
      { payment-id: new-payment-id }
      {
        advance-id: advance-id,
        merchant: (get merchant advance),
        payment-date: stacks-block-height,
        daily-sales: daily-sales,
        holdback-amount: holdback-amount,
        remaining-after-payment: new-remaining-balance
      }
    )
    
    ;; Update advance
    (map-set cash-advances
      { advance-id: advance-id }
      (merge advance {
        total-collected: new-total-collected,
        remaining-balance: new-remaining-balance
      })
    )
    
    ;; Update payments index
    (map-set advance-payments
      { advance-id: advance-id }
      { payment-ids: (unwrap! (as-max-len? (append current-payments new-payment-id) u365) err-invalid-input) }
    )
    
    ;; Check if advance is complete
    (if (<= new-remaining-balance u0)
      (begin
        (try! (complete-advance advance-id))
        (ok { completed: true, payment-id: new-payment-id }))
      (ok { completed: false, payment-id: new-payment-id }))
  )
)

;; Complete advance
(define-public (complete-advance (advance-id uint))
  (let
    (
      (advance (unwrap! (get-cash-advance advance-id) err-not-found))
      (merchant-profile (unwrap! (get-merchant-profile (get merchant advance)) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status advance) status-active) err-invalid-status)
    
    ;; Update advance
    (map-set cash-advances
      { advance-id: advance-id }
      (merge advance {
        status: status-completed,
        completion-date: (some stacks-block-height)
      })
    )
    
    ;; Update merchant profile
    (map-set merchant-profiles
      { merchant: (get merchant advance) }
      (merge merchant-profile {
        active-advance: none,
        total-repaid: (+ (get total-repaid merchant-profile) (get purchase-amount advance))
      })
    )
    
    (ok true)
  )
)

;; Reject advance application
(define-public (reject-advance (advance-id uint))
  (let
    (
      (advance (unwrap! (get-cash-advance advance-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status advance) status-pending) err-invalid-status)
    
    (map-set cash-advances
      { advance-id: advance-id }
      (merge advance { status: status-rejected })
    )
    (ok true)
  )
)

;; Mark advance as defaulted
(define-public (mark-defaulted (advance-id uint))
  (let
    (
      (advance (unwrap! (get-cash-advance advance-id) err-not-found))
      (merchant-profile (unwrap! (get-merchant-profile (get merchant advance)) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status advance) status-active) err-invalid-status)
    
    ;; Update advance
    (map-set cash-advances
      { advance-id: advance-id }
      (merge advance { status: status-defaulted })
    )
    
    ;; Update merchant profile
    (map-set merchant-profiles
      { merchant: (get merchant advance) }
      (merge merchant-profile { active-advance: none })
    )
    
    (ok true)
  )
)

