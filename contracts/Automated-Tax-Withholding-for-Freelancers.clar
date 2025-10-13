(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-insufficient-funds (err u102))
(define-constant err-invalid-percentage (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-already-exists (err u105))
(define-constant err-invoice-not-pending (err u106))

(define-constant err-subscription-not-found (err u107))
(define-constant err-subscription-not-active (err u108))
(define-constant err-payment-not-due (err u109))

(define-map freelancers
  principal
  {
    tax-rate: uint,
    savings-rate: uint,
    tax-balance: uint,
    savings-balance: uint,
    payout-balance: uint,
    active: bool
  }
)

(define-map invoices
  uint
  {
    freelancer: principal,
    client: principal,
    amount: uint,
    tax-amount: uint,
    savings-amount: uint,
    payout-amount: uint,
    status: (string-ascii 20),
    created-at: uint
  }
)

(define-data-var invoice-counter uint u0)
(define-data-var platform-fee-rate uint u250)

(define-public (register-freelancer (tax-rate uint) (savings-rate uint))
  (begin
    (asserts! (<= (+ tax-rate savings-rate) u10000) err-invalid-percentage)
    (asserts! (is-none (map-get? freelancers tx-sender)) err-already-exists)
    (ok (map-set freelancers tx-sender {
      tax-rate: tax-rate,
      savings-rate: savings-rate,
      tax-balance: u0,
      savings-balance: u0,
      payout-balance: u0,
      active: true
    }))
  )
)

(define-public (update-rates (tax-rate uint) (savings-rate uint))
  (let ((freelancer-data (unwrap! (map-get? freelancers tx-sender) err-not-found)))
    (asserts! (<= (+ tax-rate savings-rate) u10000) err-invalid-percentage)
    (ok (map-set freelancers tx-sender (merge freelancer-data {
      tax-rate: tax-rate,
      savings-rate: savings-rate
    })))
  )
)

(define-public (create-invoice (client principal) (amount uint))
  (let (
    (freelancer-data (unwrap! (map-get? freelancers tx-sender) err-not-found))
    (invoice-id (+ (var-get invoice-counter) u1))
    (tax-amount (/ (* amount (get tax-rate freelancer-data)) u10000))
    (savings-amount (/ (* amount (get savings-rate freelancer-data)) u10000))
    (platform-fee (/ (* amount (var-get platform-fee-rate)) u10000))
    (payout-amount (- amount (+ tax-amount savings-amount platform-fee)))
  )
    (asserts! (get active freelancer-data) err-unauthorized)
    (var-set invoice-counter invoice-id)
    (ok (map-set invoices invoice-id {
      freelancer: tx-sender,
      client: client,
      amount: amount,
      tax-amount: tax-amount,
      savings-amount: savings-amount,
      payout-amount: payout-amount,
      status: "pending",
      created-at: stacks-block-height
    }))
  )
)

(define-public (pay-invoice (invoice-id uint))
  (let (
    (invoice-data (unwrap! (map-get? invoices invoice-id) err-not-found))
    (freelancer (get freelancer invoice-data))
    (freelancer-data (unwrap! (map-get? freelancers freelancer) err-not-found))
  )
    (asserts! (is-eq tx-sender (get client invoice-data)) err-unauthorized)
    (asserts! (is-eq (get status invoice-data) "pending") err-invoice-not-pending)
    (try! (stx-transfer? (get amount invoice-data) tx-sender (as-contract tx-sender)))
    (map-set freelancers freelancer (merge freelancer-data {
      tax-balance: (+ (get tax-balance freelancer-data) (get tax-amount invoice-data)),
      savings-balance: (+ (get savings-balance freelancer-data) (get savings-amount invoice-data)),
      payout-balance: (+ (get payout-balance freelancer-data) (get payout-amount invoice-data))
    }))
    (ok (map-set invoices invoice-id (merge invoice-data {
      status: "paid"
    })))
  )
)

(define-public (withdraw-payout (amount uint))
  (let ((freelancer-data (unwrap! (map-get? freelancers tx-sender) err-not-found)))
    (asserts! (>= (get payout-balance freelancer-data) amount) err-insufficient-funds)
    (try! (as-contract (stx-transfer? amount tx-sender tx-sender)))
    (ok (map-set freelancers tx-sender (merge freelancer-data {
      payout-balance: (- (get payout-balance freelancer-data) amount)
    })))
  )
)

(define-public (withdraw-savings (amount uint))
  (let ((freelancer-data (unwrap! (map-get? freelancers tx-sender) err-not-found)))
    (asserts! (>= (get savings-balance freelancer-data) amount) err-insufficient-funds)
    (try! (as-contract (stx-transfer? amount tx-sender tx-sender)))
    (ok (map-set freelancers tx-sender (merge freelancer-data {
      savings-balance: (- (get savings-balance freelancer-data) amount)
    })))
  )
)

(define-public (withdraw-tax (amount uint))
  (let ((freelancer-data (unwrap! (map-get? freelancers tx-sender) err-not-found)))
    (asserts! (>= (get tax-balance freelancer-data) amount) err-insufficient-funds)
    (try! (as-contract (stx-transfer? amount tx-sender tx-sender)))
    (ok (map-set freelancers tx-sender (merge freelancer-data {
      tax-balance: (- (get tax-balance freelancer-data) amount)
    })))
  )
)

(define-public (deactivate-freelancer)
  (let ((freelancer-data (unwrap! (map-get? freelancers tx-sender) err-not-found)))
    (ok (map-set freelancers tx-sender (merge freelancer-data {
      active: false
    })))
  )
)

(define-public (reactivate-freelancer)
  (let ((freelancer-data (unwrap! (map-get? freelancers tx-sender) err-not-found)))
    (ok (map-set freelancers tx-sender (merge freelancer-data {
      active: true
    })))
  )
)

(define-public (set-platform-fee (new-rate uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-rate u1000) err-invalid-percentage)
    (ok (var-set platform-fee-rate new-rate))
  )
)

(define-public (withdraw-platform-fees (recipient principal) (amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (as-contract (stx-transfer? amount tx-sender recipient))
  )
)

(define-read-only (get-freelancer (freelancer principal))
  (map-get? freelancers freelancer)
)

(define-read-only (get-invoice (invoice-id uint))
  (map-get? invoices invoice-id)
)

(define-read-only (get-invoice-counter)
  (var-get invoice-counter)
)

(define-read-only (get-platform-fee-rate)
  (var-get platform-fee-rate)
)

(define-read-only (get-contract-balance)
  (stx-get-balance (as-contract tx-sender))
)


(define-map subscriptions
  uint
  {
    freelancer: principal,
    client: principal,
    amount: uint,
    frequency: uint,
    next-payment-block: uint,
    active: bool,
    payments-made: uint
  }
)

(define-data-var subscription-counter uint u0)

(define-public (create-subscription (freelancer principal) (amount uint) (frequency uint))
  (let (
    (subscription-id (+ (var-get subscription-counter) u1))
    (freelancer-data (unwrap! (map-get? freelancers freelancer) err-not-found))
  )
    (asserts! (get active freelancer-data) err-unauthorized)
    (var-set subscription-counter subscription-id)
    (ok (map-set subscriptions subscription-id {
      freelancer: freelancer,
      client: tx-sender,
      amount: amount,
      frequency: frequency,
      next-payment-block: (+ stacks-block-height frequency),
      active: true,
      payments-made: u0
    }))
  )
)

(define-public (execute-subscription-payment (subscription-id uint))
  (let (
    (subscription-data (unwrap! (map-get? subscriptions subscription-id) err-subscription-not-found))
    (freelancer (get freelancer subscription-data))
    (freelancer-data (unwrap! (map-get? freelancers freelancer) err-not-found))
    (tax-amount (/ (* (get amount subscription-data) (get tax-rate freelancer-data)) u10000))
    (savings-amount (/ (* (get amount subscription-data) (get savings-rate freelancer-data)) u10000))
    (platform-fee (/ (* (get amount subscription-data) (var-get platform-fee-rate)) u10000))
    (payout-amount (- (get amount subscription-data) (+ tax-amount savings-amount platform-fee)))
  )
    (asserts! (get active subscription-data) err-subscription-not-active)
    (asserts! (>= stacks-block-height (get next-payment-block subscription-data)) err-payment-not-due)
    (try! (stx-transfer? (get amount subscription-data) (get client subscription-data) (as-contract tx-sender)))
    (map-set freelancers freelancer (merge freelancer-data {
      tax-balance: (+ (get tax-balance freelancer-data) tax-amount),
      savings-balance: (+ (get savings-balance freelancer-data) savings-amount),
      payout-balance: (+ (get payout-balance freelancer-data) payout-amount)
    }))
    (ok (map-set subscriptions subscription-id (merge subscription-data {
      next-payment-block: (+ (get next-payment-block subscription-data) (get frequency subscription-data)),
      payments-made: (+ (get payments-made subscription-data) u1)
    })))
  )
)

(define-public (cancel-subscription (subscription-id uint))
  (let ((subscription-data (unwrap! (map-get? subscriptions subscription-id) err-subscription-not-found)))
    (asserts! (is-eq tx-sender (get client subscription-data)) err-unauthorized)
    (ok (map-set subscriptions subscription-id (merge subscription-data {
      active: false
    })))
  )
)

(define-read-only (get-subscription (subscription-id uint))
  (map-get? subscriptions subscription-id)
)

(define-read-only (get-subscription-counter)
  (var-get subscription-counter)
)