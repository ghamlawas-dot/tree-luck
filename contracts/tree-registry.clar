;; TreeLuck Tree Registry Contract
;; Manages tree planting registration, verification, and environmental badges

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_NOT_AUTHORIZED (err u100))
(define-constant ERR_NOT_FOUND (err u101))
(define-constant ERR_ALREADY_EXISTS (err u102))
(define-constant ERR_INVALID_PARAMS (err u103))
(define-constant ERR_ALREADY_VERIFIED (err u104))
(define-constant ERR_ENTRY_NOT_FOUND (err u105))
(define-constant ERR_INVALID_COORDINATES (err u106))
(define-constant ERR_INVALID_SPECIES (err u107))
(define-constant ERR_VERIFICATION_FAILED (err u108))

;; Tree species constants
(define-constant SPECIES_OAK "oak")
(define-constant SPECIES_MAPLE "maple")
(define-constant SPECIES_PINE "pine")
(define-constant SPECIES_WILLOW "willow")
(define-constant SPECIES_APPLE "apple")
(define-constant SPECIES_BAMBOO "bamboo")

;; Verification status constants
(define-constant STATUS_PENDING "pending")
(define-constant STATUS_VERIFIED "verified")
(define-constant STATUS_REJECTED "rejected")
(define-constant STATUS_DISPUTED "disputed")

;; Survival status constants
(define-constant SURVIVAL_UNKNOWN "unknown")
(define-constant SURVIVAL_ALIVE "alive")
(define-constant SURVIVAL_DEAD "dead")
(define-constant SURVIVAL_THRIVING "thriving")

;; Environmental badge constants
(define-constant BADGE_SEEDLING_STARTER "seedling-starter")
(define-constant BADGE_GROVE_GUARDIAN "grove-guardian")
(define-constant BADGE_FOREST_BUILDER "forest-builder")
(define-constant BADGE_SPECIES_SPECIALIST "species-specialist")
(define-constant BADGE_CANOPY_CREATOR "canopy-creator")
(define-constant BADGE_ECOSYSTEM_ENGINEER "ecosystem-engineer")
(define-constant BADGE_VERIFICATION_VOLUNTEER "verification-volunteer")
(define-constant BADGE_REFORESTATION_ROYALTY "reforestation-royalty")

;; Data Variables
(define-data-var next-entry-id uint u1)
(define-data-var total-trees-planted uint u0)
(define-data-var total-verified-trees uint u0)
(define-data-var total-active-planters uint u0)
(define-data-var total-verifications-performed uint u0)

;; Data Maps
(define-map tree-planting-entries
  { entry-id: uint }
  {
    planter: principal,
    tree-species: (string-ascii 50),
    planting-location: (string-utf8 150),
    latitude: int,
    longitude: int,
    planting-date: uint,
    verification-status: (string-ascii 20),
    verified-by: (optional principal),
    verification-date: (optional uint),
    survival-status: (string-ascii 20),
    lottery-eligible: bool,
    environmental-impact: uint,
    metadata-uri: (string-utf8 200)
  }
)

(define-map planter-profiles
  { planter: principal }
  {
    total-trees-planted: uint,
    verified-trees: uint,
    environmental-score: uint,
    badges-earned: (list 10 (string-ascii 30)),
    first-plant-date: uint,
    last-activity: uint,
    lottery-wins: uint,
    total-winnings: uint,
    reputation-score: uint,
    verifications-performed: uint
  }
)

(define-map species-stats
  { species: (string-ascii 50) }
  {
    total-planted: uint,
    verified-count: uint,
    survival-rate: uint,
    average-impact: uint,
    top-planter: (optional principal)
  }
)

(define-map verification-requests
  { entry-id: uint, verifier: principal }
  {
    verification-vote: bool,
    verification-notes: (string-utf8 200),
    verification-timestamp: uint,
    weight: uint
  }
)

(define-map location-stats
  { location-hash: (buff 20) }
  {
    total-trees: uint,
    verified-trees: uint,
    active-planters: uint,
    last-activity: uint
  }
)

;; Tree Planting Registration
(define-public (register-tree-planting
    (tree-species (string-ascii 50))
    (planting-location (string-utf8 150))
    (latitude int)
    (longitude int)
    (metadata-uri (string-utf8 200))
  )
  (let (
    (entry-id (var-get next-entry-id))
    (current-profile (default-to
      {
        total-trees-planted: u0,
        verified-trees: u0,
        environmental-score: u0,
        badges-earned: (list),
        first-plant-date: stacks-block-height,
        last-activity: stacks-block-height,
        lottery-wins: u0,
        total-winnings: u0,
        reputation-score: u50,
        verifications-performed: u0
      }
      (map-get? planter-profiles { planter: tx-sender })
    ))
    (location-hash (hash160 (+ latitude longitude)))
  )
    ;; Validate inputs
    (asserts! (> (len tree-species) u0) ERR_INVALID_SPECIES)
    (asserts! (> (len planting-location) u0) ERR_INVALID_PARAMS)
    (asserts! (and (>= latitude -900000) (<= latitude 900000)) ERR_INVALID_COORDINATES)
    (asserts! (and (>= longitude -1800000) (<= longitude 1800000)) ERR_INVALID_COORDINATES)
    
    ;; Calculate environmental impact score
    (let (
      (impact-score (calculate-environmental-impact tree-species latitude longitude))
    )
      ;; Register tree planting entry
      (map-set tree-planting-entries
        { entry-id: entry-id }
        {
          planter: tx-sender,
          tree-species: tree-species,
          planting-location: planting-location,
          latitude: latitude,
          longitude: longitude,
          planting-date: stacks-block-height,
          verification-status: STATUS_PENDING,
          verified-by: none,
          verification-date: none,
          survival-status: SURVIVAL_UNKNOWN,
          lottery-eligible: false,
          environmental-impact: impact-score,
          metadata-uri: metadata-uri
        }
      )
    )
    
    ;; Update planter profile
    (map-set planter-profiles
      { planter: tx-sender }
      {
        total-trees-planted: (+ (get total-trees-planted current-profile) u1),
        verified-trees: (get verified-trees current-profile),
        environmental-score: (+ (get environmental-score current-profile) (calculate-environmental-impact tree-species latitude longitude)),
        badges-earned: (get badges-earned current-profile),
        first-plant-date: (if (is-eq (get total-trees-planted current-profile) u0) 
                           stacks-block-height 
                           (get first-plant-date current-profile)),
        last-activity: stacks-block-height,
        lottery-wins: (get lottery-wins current-profile),
        total-winnings: (get total-winnings current-profile),
        reputation-score: (get reputation-score current-profile),
        verifications-performed: (get verifications-performed current-profile)
      }
    )
    
    ;; Update species stats
    (let (
      (current-species-stats (default-to
        { total-planted: u0, verified-count: u0, survival-rate: u0, average-impact: u0, top-planter: none }
        (map-get? species-stats { species: tree-species })
      ))
    )
      (map-set species-stats
        { species: tree-species }
        (merge current-species-stats {
          total-planted: (+ (get total-planted current-species-stats) u1),
          average-impact: (/ (+ (* (get average-impact current-species-stats) (get total-planted current-species-stats)) 
                               (calculate-environmental-impact tree-species latitude longitude))
                            (+ (get total-planted current-species-stats) u1))
        })
      )
    )
    
    ;; Update location stats
    (let (
      (current-location-stats (default-to
        { total-trees: u0, verified-trees: u0, active-planters: u0, last-activity: u0 }
        (map-get? location-stats { location-hash: location-hash })
      ))
    )
      (map-set location-stats
        { location-hash: location-hash }
        (merge current-location-stats {
          total-trees: (+ (get total-trees current-location-stats) u1),
          last-activity: stacks-block-height
        })
      )
    )
    
    ;; Update global counters
    (var-set next-entry-id (+ entry-id u1))
    (var-set total-trees-planted (+ (var-get total-trees-planted) u1))
    
    ;; Check and award badges
    (award-badges-if-eligible tx-sender)
    
    (ok entry-id)
  )
)

;; Verification System
(define-public (verify-planting 
    (entry-id uint) 
    (verification-approved bool) 
    (verification-notes (string-utf8 200))
  )
  (let (
    (entry (unwrap! (map-get? tree-planting-entries { entry-id: entry-id }) ERR_ENTRY_NOT_FOUND))
    (verifier-profile (default-to
      {
        total-trees-planted: u0,
        verified-trees: u0,
        environmental-score: u0,
        badges-earned: (list),
        first-plant-date: stacks-block-height,
        last-activity: stacks-block-height,
        lottery-wins: u0,
        total-winnings: u0,
        reputation-score: u50,
        verifications-performed: u0
      }
      (map-get? planter-profiles { planter: tx-sender })
    ))
  )
    ;; Check entry is pending verification
    (asserts! (is-eq (get verification-status entry) STATUS_PENDING) ERR_ALREADY_VERIFIED)
    
    ;; Verifier cannot verify their own planting
    (asserts! (not (is-eq tx-sender (get planter entry))) ERR_NOT_AUTHORIZED)
    
    ;; Record verification vote
    (map-set verification-requests
      { entry-id: entry-id, verifier: tx-sender }
      {
        verification-vote: verification-approved,
        verification-notes: verification-notes,
        verification-timestamp: stacks-block-height,
        weight: (get reputation-score verifier-profile)
      }
    )
    
    ;; Update entry verification status
    (map-set tree-planting-entries
      { entry-id: entry-id }
      (merge entry {
        verification-status: (if verification-approved STATUS_VERIFIED STATUS_REJECTED),
        verified-by: (some tx-sender),
        verification-date: (some stacks-block-height),
        lottery-eligible: verification-approved
      })
    )
    
    ;; If verified, update planter's verified tree count
    (if verification-approved
      (let (
        (planter-profile (unwrap! (map-get? planter-profiles { planter: (get planter entry) }) ERR_NOT_FOUND))
      )
        (map-set planter-profiles
          { planter: (get planter entry) }
          (merge planter-profile {
            verified-trees: (+ (get verified-trees planter-profile) u1)
          })
        )
        (var-set total-verified-trees (+ (var-get total-verified-trees) u1))
      )
      true
    )
    
    ;; Update verifier's profile
    (map-set planter-profiles
      { planter: tx-sender }
      (merge verifier-profile {
        verifications-performed: (+ (get verifications-performed verifier-profile) u1),
        reputation-score: (if (<= (+ (get reputation-score verifier-profile) u1) u100)
                           (+ (get reputation-score verifier-profile) u1)
                           u100),
        last-activity: stacks-block-height
      })
    )
    
    (var-set total-verifications-performed (+ (var-get total-verifications-performed) u1))
    
    (ok verification-approved)
  )
)

;; Environmental Impact Calculation
(define-private (calculate-environmental-impact (species (string-ascii 50)) (latitude int) (longitude int))
  (let (
    ;; Species impact multiplier
    (species-multiplier (if (is-eq species SPECIES_OAK) u20
      (if (is-eq species SPECIES_MAPLE) u18
      (if (is-eq species SPECIES_PINE) u15
      (if (is-eq species SPECIES_WILLOW) u12
      (if (is-eq species SPECIES_APPLE) u10
      (if (is-eq species SPECIES_BAMBOO) u25
      u10)))))))
    ;; Climate zone bonus (simplified)
    (climate-bonus (if (and (> latitude 230000) (< latitude 660000)) u5 u2)) ;; temperate zones get bonus
  )
    (+ species-multiplier climate-bonus)
  )
)

;; Badge Award System
(define-private (award-badges-if-eligible (planter principal))
  (let (
    (profile (unwrap-panic (map-get? planter-profiles { planter: planter })))
    (current-badges (get badges-earned profile))
  )
    (let (
      (new-badges (fold check-badge-eligibility 
        (list 
          { badge: BADGE_SEEDLING_STARTER, requirement: u1, type: "trees-planted" }
          { badge: BADGE_GROVE_GUARDIAN, requirement: u10, type: "trees-planted" }
          { badge: BADGE_FOREST_BUILDER, requirement: u50, type: "trees-planted" }
          { badge: BADGE_CANOPY_CREATOR, requirement: u100, type: "trees-planted" }
          { badge: BADGE_ECOSYSTEM_ENGINEER, requirement: u500, type: "trees-planted" }
          { badge: BADGE_REFORESTATION_ROYALTY, requirement: u1000, type: "trees-planted" }
          { badge: BADGE_VERIFICATION_VOLUNTEER, requirement: u5, type: "verifications" }
        )
        { profile: profile, badges: current-badges }
      ))
    )
      (map-set planter-profiles
        { planter: planter }
        (merge profile { badges-earned: (get badges new-badges) })
      )
    )
  )
)

(define-private (check-badge-eligibility 
  (badge-req { badge: (string-ascii 30), requirement: uint, type: (string-ascii 20) })
  (state { profile: { total-trees-planted: uint, verified-trees: uint, environmental-score: uint, badges-earned: (list 10 (string-ascii 30)), first-plant-date: uint, last-activity: uint, lottery-wins: uint, total-winnings: uint, reputation-score: uint, verifications-performed: uint }, badges: (list 10 (string-ascii 30)) })
)
  (let (
    (profile (get profile state))
    (current-badges (get badges state))
    (badge-name (get badge badge-req))
    (requirement (get requirement badge-req))
    (req-type (get type badge-req))
  )
    (if (and 
      (not (is-some (index-of current-badges badge-name)))
      (if (is-eq req-type "trees-planted") 
        (>= (get total-trees-planted profile) requirement)
      (if (is-eq req-type "verifications") 
        (>= (get verifications-performed profile) requirement)
        false))
    )
      { profile: profile, badges: (unwrap-panic (as-max-len? (append current-badges badge-name) u10)) }
      state
    )
  )
)

;; Survival Status Update
(define-public (update-survival-status (entry-id uint) (new-status (string-ascii 20)))
  (let (
    (entry (unwrap! (map-get? tree-planting-entries { entry-id: entry-id }) ERR_ENTRY_NOT_FOUND))
  )
    ;; Only planter or verifier can update survival status
    (asserts! (or 
      (is-eq tx-sender (get planter entry))
      (is-eq (some tx-sender) (get verified-by entry))
    ) ERR_NOT_AUTHORIZED)
    
    (map-set tree-planting-entries
      { entry-id: entry-id }
      (merge entry { survival-status: new-status })
    )
    
    (ok true)
  )
)

;; Read-only functions
(define-read-only (get-tree-entry (entry-id uint))
  (map-get? tree-planting-entries { entry-id: entry-id })
)

(define-read-only (get-planter-profile (planter principal))
  (map-get? planter-profiles { planter: planter })
)

(define-read-only (get-species-stats (species (string-ascii 50)))
  (map-get? species-stats { species: species })
)

(define-read-only (get-verification-request (entry-id uint) (verifier principal))
  (map-get? verification-requests { entry-id: entry-id, verifier: verifier })
)

(define-read-only (get-total-trees-planted)
  (var-get total-trees-planted)
)

(define-read-only (get-total-verified-trees)
  (var-get total-verified-trees)
)

(define-read-only (get-total-active-planters)
  (var-get total-active-planters)
)

(define-read-only (is-lottery-eligible (entry-id uint))
  (match (map-get? tree-planting-entries { entry-id: entry-id })
    entry (get lottery-eligible entry)
    false
  )
)

(define-read-only (calculate-planter-environmental-score (planter principal))
  (match (map-get? planter-profiles { planter: planter })
    profile (get environmental-score profile)
    u0
  )
)

;; title: tree-registry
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

