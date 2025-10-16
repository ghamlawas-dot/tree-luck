;; TreeLuck Lottery Engine Contract
;; Manages lottery pools, random draws, funding, and payouts for tree planters

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u200))
(define-constant ERR_POOL_NOT_FOUND (err u201))
(define-constant ERR_INVALID_PARAMS (err u202))
(define-constant ERR_POOL_CLOSED (err u203))
(define-constant ERR_INSUFFICIENT_FUNDS (err u204))
(define-constant ERR_ALREADY_ENTERED (err u205))
(define-constant ERR_NOT_ELIGIBLE (err u206))
(define-constant ERR_NO_WINNER (err u207))
(define-constant ERR_DRAW_NOT_READY (err u208))

;; Pool status constants
(define-constant POOL_OPEN "open")
(define-constant POOL_DRAWN "drawn")
(define-constant POOL_CLOSED "closed")

;; Data Variables
(define-data-var next-pool-id uint u1)
(define-data-var total-pools uint u0)
(define-data-var total-entries uint u0)
(define-data-var total-payouts uint u0)
(define-data-var treasury-balance uint u0)

;; Data Maps
(define-map lottery-pools
  { pool-id: uint }
  {
    pool-name: (string-ascii 50),
    reward-amount: uint,
    entry-fee: uint,
    max-participants: uint,
    current-participants: uint,
    drawing-block: uint,
    status: (string-ascii 20),
    species-requirement: (optional (string-ascii 50)),
    minimum-trees: uint,
    winner: (optional principal),
    created-at: uint
  }
)

(define-map pool-entries
  { pool-id: uint, index: uint }
  {
    participant: principal,
    weight: uint,
    entered-at: uint
  }
)

(define-map pool-entry-index
  { pool-id: uint, participant: principal }
  { index: uint }
)

(define-map participant-stats
  { participant: principal }
  {
    entries-made: uint,
    pools-won: uint,
    total-won: uint,
    last-entry-at: uint
  }
)

;; Eligibility cache (optional usage by front-end; here we use a simple allow-all approach)
(define-map eligibility-cache
  { participant: principal }
  {
    eligible: bool,
    last-checked: uint
  }
)

;; Helper: pseudo-random using block hash entropy (simplified)
(define-private (random-index (upper uint) (salt uint))
  (let (
    (combined-entropy (+ stacks-block-height salt))
  )
    (if (> upper u0) (mod combined-entropy upper) u0)
  )
)

;; Administrative: fund pool treasury
(define-public (fund-lottery-treasury (amount uint))
  (begin
    (asserts! (> amount u0) ERR_INVALID_PARAMS)
    (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
    (var-set treasury-balance (+ (var-get treasury-balance) amount))
    (ok (var-get treasury-balance))
  )
)

;; Create lottery pool
(define-public (create-lottery-pool
    (pool-name (string-ascii 50))
    (reward-amount uint)
    (entry-fee uint)
    (max-participants uint)
    (blocks-until-draw uint)
    (species-requirement (optional (string-ascii 50)))
    (minimum-trees uint)
  )
  (let (
    (pool-id (var-get next-pool-id))
  )
    (asserts! (> (len pool-name) u0) ERR_INVALID_PARAMS)
    (asserts! (> reward-amount u0) ERR_INVALID_PARAMS)
    (asserts! (> max-participants u0) ERR_INVALID_PARAMS)

    (map-set lottery-pools
      { pool-id: pool-id }
      {
        pool-name: pool-name,
        reward-amount: reward-amount,
        entry-fee: entry-fee,
        max-participants: max-participants,
        current-participants: u0,
        drawing-block: (+ stacks-block-height blocks-until-draw),
        status: POOL_OPEN,
        species-requirement: species-requirement,
        minimum-trees: minimum-trees,
        winner: none,
        created-at: stacks-block-height
      }
    )

    (var-set next-pool-id (+ pool-id u1))
    (var-set total-pools (+ (var-get total-pools) u1))
    (ok pool-id)
  )
)

;; Enter lottery pool
(define-public (enter-lottery (pool-id uint) (entry-fee-paid uint))
  (let (
    (pool (unwrap! (map-get? lottery-pools { pool-id: pool-id }) ERR_POOL_NOT_FOUND))
    (existing (map-get? pool-entry-index { pool-id: pool-id, participant: tx-sender }))
  )
    (asserts! (is-eq (get status pool) POOL_OPEN) ERR_POOL_CLOSED)
    (asserts! (< (get current-participants pool) (get max-participants pool)) ERR_POOL_CLOSED)
    (asserts! (is-none existing) ERR_ALREADY_ENTERED)

    ;; Collect entry fee if any
    (if (> (get entry-fee pool) u0)
      (begin
        (asserts! (is-eq entry-fee-paid (get entry-fee pool)) ERR_INVALID_PARAMS)
        (try! (stx-transfer? entry-fee-paid tx-sender (as-contract tx-sender)))
        (var-set treasury-balance (+ (var-get treasury-balance) entry-fee-paid))
      )
      true
    )

    (let (
      (idx (get current-participants pool))
      (weight u1)
    )
      (map-set pool-entries { pool-id: pool-id, index: idx } { participant: tx-sender, weight: weight, entered-at: stacks-block-height })
      (map-set pool-entry-index { pool-id: pool-id, participant: tx-sender } { index: idx })
      (map-set lottery-pools { pool-id: pool-id } (merge pool { current-participants: (+ idx u1) }))
      (var-set total-entries (+ (var-get total-entries) u1))
    )

    (ok true)
  )
)

;; Execute lottery draw
(define-public (execute-lottery-draw (pool-id uint))
  (let (
    (pool (unwrap! (map-get? lottery-pools { pool-id: pool-id }) ERR_POOL_NOT_FOUND))
  )
    (asserts! (is-eq (get status pool) POOL_OPEN) ERR_POOL_CLOSED)
    (asserts! (>= stacks-block-height (get drawing-block pool)) ERR_DRAW_NOT_READY)
    (asserts! (> (get current-participants pool) u0) ERR_NO_WINNER)
    (asserts! (>= (var-get treasury-balance) (get reward-amount pool)) ERR_INSUFFICIENT_FUNDS)

    (let (
      (rand (random-index (get current-participants pool) pool-id))
      (entry (unwrap! (map-get? pool-entries { pool-id: pool-id, index: rand }) ERR_NO_WINNER))
      (winner (get participant entry))
    )
      ;; mark pool as drawn and set winner
      (map-set lottery-pools
        { pool-id: pool-id }
        (merge pool { status: POOL_DRAWN, winner: (some winner) })
      )
      (ok winner)
    )
  )
)

;; Claim lottery winnings
(define-public (claim-lottery-winnings (pool-id uint))
  (let (
    (pool (unwrap! (map-get? lottery-pools { pool-id: pool-id }) ERR_POOL_NOT_FOUND))
    (maybe-winner (get winner pool))
  )
    (match maybe-winner
      some-winner
        (begin
          (asserts! (is-eq tx-sender some-winner) ERR_NOT_AUTHORIZED)
          (asserts! (>= (var-get treasury-balance) (get reward-amount pool)) ERR_INSUFFICIENT_FUNDS)
          (try! (as-contract (stx-transfer? (get reward-amount pool) tx-sender some-winner)))
          (var-set treasury-balance (- (var-get treasury-balance) (get reward-amount pool)))
          (var-set total-payouts (+ (var-get total-payouts) (get reward-amount pool)))
          (map-set lottery-pools { pool-id: pool-id } (merge pool { status: POOL_CLOSED }))
          (ok (get reward-amount pool))
        )
      (err u999)
    )
  )
)

;; Read-only functions
(define-read-only (get-pool-info (pool-id uint))
  (map-get? lottery-pools { pool-id: pool-id })
)

(define-read-only (get-pool-entry (pool-id uint) (index uint))
  (map-get? pool-entries { pool-id: pool-id, index: index })
)

(define-read-only (get-participant-stats (participant principal))
  (map-get? participant-stats { participant: participant })
)

(define-read-only (get-treasury-balance)
  (var-get treasury-balance)
)

(define-read-only (get-lottery-stats)
  {
    total-pools: (var-get total-pools),
    total-entries: (var-get total-entries),
    total-payouts: (var-get total-payouts),
    treasury-balance: (var-get treasury-balance)
  }
)

;; title: lottery-engine
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;

