;; School Fundraiser Smart Contract
;; Robust implementation with full fundraising features

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-UNAUTHORIZED (err u401))
(define-constant ERR-INVALID-AMOUNT (err u400))
(define-constant ERR-GOAL-REACHED (err u402))
(define-constant ERR-INSUFFICIENT-FUNDS (err u403))
(define-constant ERR-CAMPAIGN-INACTIVE (err u404))
(define-constant ERR-ALREADY-WITHDRAWN (err u405))

;; Data Variables
(define-data-var fundraiser-goal uint u0)
(define-data-var total-raised uint u0)
(define-data-var campaign-active bool false)
(define-data-var campaign-name (string-ascii 100) "")
(define-data-var withdrawal-enabled bool false)
(define-data-var admin-address principal CONTRACT-OWNER)

;; Maps for tracking
(define-map donors principal uint)
(define-map donation-history principal (list 50 {amount: uint, timestamp: uint}))
(define-map withdrawals principal {amount: uint, timestamp: uint})

;; Initialize fundraiser campaign
(define-public (initialize-campaign (goal uint) (name (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender (var-get admin-address)) ERR-UNAUTHORIZED)
    (asserts! (> goal u0) ERR-INVALID-AMOUNT)
    (var-set fundraiser-goal goal)
    (var-set campaign-name name)
    (var-set campaign-active true)
    (var-set total-raised u0)
    (ok true)
  )
)

;; Make a donation
(define-public (donate (amount uint))
  (begin
    (asserts! (var-get campaign-active) ERR-CAMPAIGN-INACTIVE)
    (asserts! (> amount u0) ERR-INVALID-AMOUNT)
    (asserts! (< (var-get total-raised) (var-get fundraiser-goal)) ERR-GOAL-REACHED)
    
    ;; Transfer STX from donor to contract
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    
    ;; Update donor balance
    (map-set donors tx-sender 
      (+ (default-to u0 (map-get? donors tx-sender)) amount))
    
    ;; Update total raised
    (var-set total-raised (+ (var-get total-raised) amount))
    
    ;; Record donation history
    (map-set donation-history tx-sender
      (unwrap-panic (as-max-len? 
        (append (default-to (list) (map-get? donation-history tx-sender))
          {amount: amount, timestamp: block-height})
        u50)))
    
    (ok amount)
  )
)

;; Get donor contribution
(define-read-only (get-donor-amount (donor principal))
  (default-to u0 (map-get? donors donor))
)

;; Get campaign progress
(define-read-only (get-campaign-progress)
  {
    goal: (var-get fundraiser-goal),
    raised: (var-get total-raised),
    remaining: (- (var-get fundraiser-goal) (var-get total-raised)),
    percentage: (if (> (var-get fundraiser-goal) u0)
      (/ (* (var-get total-raised) u100) (var-get fundraiser-goal))
      u0),
    active: (var-get campaign-active),
    name: (var-get campaign-name)
  }
)

;; Check if goal is reached
(define-read-only (is-goal-reached)
  (>= (var-get total-raised) (var-get fundraiser-goal))
)

;; Enable withdrawal phase
(define-public (enable-withdrawal)
  (begin
    (asserts! (is-eq tx-sender (var-get admin-address)) ERR-UNAUTHORIZED)
    (asserts! (is-goal-reached) ERR-INSUFFICIENT-FUNDS)
    (var-set withdrawal-enabled true)
    (var-set campaign-active false)
    (ok true)
  )
)

;; Withdraw funds (admin only)
(define-public (withdraw-funds (amount uint))
  (begin
    (asserts! (is-eq tx-sender (var-get admin-address)) ERR-UNAUTHORIZED)
    (asserts! (var-get withdrawal-enabled) ERR-CAMPAIGN-INACTIVE)
    (asserts! (<= amount (var-get total-raised)) ERR-INSUFFICIENT-FUNDS)
    (asserts! (is-none (map-get? withdrawals tx-sender)) ERR-ALREADY-WITHDRAWN)
    
    ;; Transfer funds from contract to admin
    (try! (as-contract (stx-transfer? amount (as-contract tx-sender) tx-sender)))
    
    ;; Record withdrawal
    (map-set withdrawals tx-sender {amount: amount, timestamp: block-height})
    
    ;; Update total raised
    (var-set total-raised (- (var-get total-raised) amount))
    
    (ok amount)
  )
)

;; Get donor history
(define-read-only (get-donor-history (donor principal))
  (default-to (list) (map-get? donation-history donor))
)

;; Get contract balance
(define-read-only (get-contract-balance)
  (stx-get-balance (as-contract tx-sender))
)

;; End campaign
(define-public (end-campaign)
  (begin
    (asserts! (is-eq tx-sender (var-get admin-address)) ERR-UNAUTHORIZED)
    (var-set campaign-active false)
    (ok true)
  )
)

;; Transfer admin rights
(define-public (transfer-admin (new-admin principal))
  (begin
    (asserts! (is-eq tx-sender (var-get admin-address)) ERR-UNAUTHORIZED)
    (var-set admin-address new-admin)
    (ok true)
  )
)

;; Get campaign details
(define-read-only (get-campaign-details)
  {
    name: (var-get campaign-name),
    goal: (var-get fundraiser-goal),
    raised: (var-get total-raised),
    active: (var-get campaign-active),
    admin: (var-get admin-address),
    withdrawal-enabled: (var-get withdrawal-enabled)
  }
)
