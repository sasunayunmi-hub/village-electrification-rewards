;; Village Electrification Rewards System
;; A contract that rewards communities when their off-grid electrification projects achieve sustainability targets

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-already-claimed (err u106))
(define-constant err-milestone-not-verified (err u107))
(define-constant err-invalid-percentage (err u108))
(define-constant err-targets-not-met (err u109))
(define-constant err-project-inactive (err u110))

;; Data Variables
(define-data-var project-counter uint u0)
(define-data-var milestone-counter uint u0)
(define-data-var reward-counter uint u0)
(define-data-var base-reward-amount uint u1000000000) ;; 1000 STX in microSTX
(define-data-var reward-multiplier uint u100) ;; Base 100 = 1.0x
(define-data-var minimum-uptime-percentage uint u70)
(define-data-var minimum-energy-output uint u10000) ;; kWh

;; Project status types
(define-constant status-pending u1)
(define-constant status-active u2)
(define-constant status-verified u3)
(define-constant status-suspended u4)
(define-constant status-completed u5)

;; Data Maps

;; Projects: Stores village electrification project details
(define-map projects
  { project-id: uint }
  {
    project-name: (string-ascii 100),
    location: (string-ascii 150),
    installed-capacity: uint, ;; in watts
    beneficiary-count: uint,
    representative: principal,
    registration-block: uint,
    status: uint,
    total-energy-generated: uint, ;; kWh
    operational-days: uint,
    last-update-block: uint,
    sustainability-score: uint ;; 0-100
  }
)

;; Milestones: Records achievement of sustainability targets
(define-map milestones
  { milestone-id: uint }
  {
    project-id: uint,
    achievement-date: uint,
    uptime-percentage: uint,
    energy-generated: uint,
    verification-block: uint,
    verified-by: principal,
    sustainability-score: uint,
    notes: (string-ascii 200)
  }
)

;; Project Milestones: Links projects to their milestones
(define-map project-milestones
  { project-id: uint, milestone-index: uint }
  { milestone-id: uint }
)

;; Milestone Count: Tracks number of milestones per project
(define-map project-milestone-count
  { project-id: uint }
  { count: uint }
)

;; Rewards: Tracks reward distributions
(define-map rewards
  { reward-id: uint }
  {
    project-id: uint,
    recipient: principal,
    amount: uint,
    milestone-id: uint,
    claimed: bool,
    distribution-block: uint,
    claim-block: uint
  }
)

;; Project Rewards: Links projects to their rewards
(define-map project-rewards
  { project-id: uint, reward-index: uint }
  { reward-id: uint }
)

;; Project Reward Count: Tracks number of rewards per project
(define-map project-reward-count
  { project-id: uint }
  { count: uint }
)

;; Sustainability Targets: Defines targets for each project
(define-map sustainability-targets
  { project-id: uint }
  {
    target-uptime: uint,
    target-energy: uint,
    target-operational-days: uint,
    review-period-blocks: uint
  }
)

;; Operational Data: Stores periodic operational metrics
(define-map operational-data
  { project-id: uint, data-index: uint }
  {
    reporting-block: uint,
    uptime-percentage: uint,
    energy-output: uint,
    maintenance-performed: bool,
    reported-by: principal
  }
)

;; Operational Data Count: Tracks number of data entries per project
(define-map operational-data-count
  { project-id: uint }
  { count: uint }
)

;; Read-only functions

(define-read-only (get-project-details (project-id uint))
  (map-get? projects { project-id: project-id })
)

(define-read-only (get-milestone-details (milestone-id uint))
  (map-get? milestones { milestone-id: milestone-id })
)

(define-read-only (get-reward-details (reward-id uint))
  (map-get? rewards { reward-id: reward-id })
)

(define-read-only (get-project-milestone (project-id uint) (milestone-index uint))
  (map-get? project-milestones { project-id: project-id, milestone-index: milestone-index })
)

(define-read-only (get-project-milestone-count (project-id uint))
  (default-to { count: u0 }
    (map-get? project-milestone-count { project-id: project-id }))
)

(define-read-only (get-project-reward (project-id uint) (reward-index uint))
  (map-get? project-rewards { project-id: project-id, reward-index: reward-index })
)

(define-read-only (get-project-reward-count (project-id uint))
  (default-to { count: u0 }
    (map-get? project-reward-count { project-id: project-id }))
)

(define-read-only (get-sustainability-targets (project-id uint))
  (map-get? sustainability-targets { project-id: project-id })
)

(define-read-only (get-operational-data (project-id uint) (data-index uint))
  (map-get? operational-data { project-id: project-id, data-index: data-index })
)

(define-read-only (get-operational-data-count (project-id uint))
  (default-to { count: u0 }
    (map-get? operational-data-count { project-id: project-id }))
)

(define-read-only (get-current-project-count)
  (var-get project-counter)
)

(define-read-only (get-current-milestone-count)
  (var-get milestone-counter)
)

(define-read-only (get-current-reward-count)
  (var-get reward-counter)
)

(define-read-only (get-base-reward-amount)
  (var-get base-reward-amount)
)

(define-read-only (get-reward-multiplier)
  (var-get reward-multiplier)
)

(define-read-only (calculate-reward-amount (sustainability-score uint))
  (let
    (
      (base (var-get base-reward-amount))
      (multiplier (var-get reward-multiplier))
      (score-bonus (if (>= sustainability-score u90)
                      u200  ;; 2.0x for 90%+
                      (if (>= sustainability-score u80)
                        u150  ;; 1.5x for 80-89%
                        u100))) ;; 1.0x for 70-79%
    )
    (/ (* (* base multiplier) score-bonus) u10000)
  )
)

(define-read-only (check-targets-met (project-id uint) (uptime uint) (energy uint))
  (match (get-sustainability-targets project-id)
    targets
      (and
        (>= uptime (get target-uptime targets))
        (>= energy (get target-energy targets)))
    false)
)

;; Public functions

;; Register a new village electrification project
(define-public (register-village-project
  (project-name (string-ascii 100))
  (location (string-ascii 150))
  (installed-capacity uint)
  (beneficiary-count uint)
  (representative principal))
  (let
    (
      (new-project-id (+ (var-get project-counter) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (> installed-capacity u0) err-invalid-status)
    (asserts! (> beneficiary-count u0) err-invalid-status)
    
    (map-set projects
      { project-id: new-project-id }
      {
        project-name: project-name,
        location: location,
        installed-capacity: installed-capacity,
        beneficiary-count: beneficiary-count,
        representative: representative,
        registration-block: stacks-block-height,
        status: status-active,
        total-energy-generated: u0,
        operational-days: u0,
        last-update-block: stacks-block-height,
        sustainability-score: u0
      })
    
    (map-set project-milestone-count
      { project-id: new-project-id }
      { count: u0 })
    
    (map-set project-reward-count
      { project-id: new-project-id }
      { count: u0 })
    
    (map-set operational-data-count
      { project-id: new-project-id }
      { count: u0 })
    
    (var-set project-counter new-project-id)
    (ok new-project-id)
  )
)

;; Set sustainability targets for a project
(define-public (set-sustainability-targets
  (project-id uint)
  (target-uptime uint)
  (target-energy uint)
  (target-operational-days uint)
  (review-period-blocks uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-some (get-project-details project-id)) err-not-found)
    (asserts! (<= target-uptime u100) err-invalid-percentage)
    
    (ok (map-set sustainability-targets
      { project-id: project-id }
      {
        target-uptime: target-uptime,
        target-energy: target-energy,
        target-operational-days: target-operational-days,
        review-period-blocks: review-period-blocks
      }))
  )
)

;; Record operational data for a project
(define-public (record-operational-data
  (project-id uint)
  (uptime-percentage uint)
  (energy-output uint))
  (let
    (
      (project (unwrap! (get-project-details project-id) err-not-found))
      (data-count (get count (get-operational-data-count project-id)))
      (new-data-index (+ data-count u1))
    )
    (asserts! (or (is-eq tx-sender contract-owner)
                  (is-eq tx-sender (get representative project)))
              err-unauthorized)
    (asserts! (is-eq (get status project) status-active) err-project-inactive)
    (asserts! (<= uptime-percentage u100) err-invalid-percentage)
    
    (map-set operational-data
      { project-id: project-id, data-index: new-data-index }
      {
        reporting-block: stacks-block-height,
        uptime-percentage: uptime-percentage,
        energy-output: energy-output,
        maintenance-performed: true,
        reported-by: tx-sender
      })
    
    (map-set operational-data-count
      { project-id: project-id }
      { count: new-data-index })
    
    (map-set projects
      { project-id: project-id }
      (merge project {
        total-energy-generated: (+ (get total-energy-generated project) energy-output),
        operational-days: (+ (get operational-days project) u1),
        last-update-block: stacks-block-height
      }))
    
    (ok new-data-index)
  )
)

;; Verify milestone achievement and calculate sustainability score
(define-public (verify-milestone
  (project-id uint)
  (uptime-percentage uint)
  (energy-generated uint)
  (notes (string-ascii 200)))
  (let
    (
      (project (unwrap! (get-project-details project-id) err-not-found))
      (new-milestone-id (+ (var-get milestone-counter) u1))
      (milestone-count (get count (get-project-milestone-count project-id)))
      (new-milestone-index (+ milestone-count u1))
      (sustainability-score (calculate-sustainability-score uptime-percentage energy-generated (get installed-capacity project)))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-eq (get status project) status-active) err-project-inactive)
    (asserts! (<= uptime-percentage u100) err-invalid-percentage)
    (asserts! (check-targets-met project-id uptime-percentage energy-generated) err-targets-not-met)
    
    (map-set milestones
      { milestone-id: new-milestone-id }
      {
        project-id: project-id,
        achievement-date: stacks-block-height,
        uptime-percentage: uptime-percentage,
        energy-generated: energy-generated,
        verification-block: stacks-block-height,
        verified-by: tx-sender,
        sustainability-score: sustainability-score,
        notes: notes
      })
    
    (map-set project-milestones
      { project-id: project-id, milestone-index: new-milestone-index }
      { milestone-id: new-milestone-id })
    
    (map-set project-milestone-count
      { project-id: project-id }
      { count: new-milestone-index })
    
    (map-set projects
      { project-id: project-id }
      (merge project {
        status: status-verified,
        sustainability-score: sustainability-score,
        last-update-block: stacks-block-height
      }))
    
    (var-set milestone-counter new-milestone-id)
    (try! (create-reward project-id new-milestone-id sustainability-score))
    (ok new-milestone-id)
  )
)

;; Internal function to create a reward
(define-private (create-reward (project-id uint) (milestone-id uint) (sustainability-score uint))
  (let
    (
      (project (unwrap! (get-project-details project-id) err-not-found))
      (new-reward-id (+ (var-get reward-counter) u1))
      (reward-count (get count (get-project-reward-count project-id)))
      (new-reward-index (+ reward-count u1))
      (reward-amount (calculate-reward-amount sustainability-score))
    )
    (map-set rewards
      { reward-id: new-reward-id }
      {
        project-id: project-id,
        recipient: (get representative project),
        amount: reward-amount,
        milestone-id: milestone-id,
        claimed: false,
        distribution-block: stacks-block-height,
        claim-block: u0
      })
    
    (map-set project-rewards
      { project-id: project-id, reward-index: new-reward-index }
      { reward-id: new-reward-id })
    
    (map-set project-reward-count
      { project-id: project-id }
      { count: new-reward-index })
    
    (var-set reward-counter new-reward-id)
    (ok new-reward-id)
  )
)

;; Claim reward for verified milestone
(define-public (claim-reward (reward-id uint))
  (let
    (
      (reward (unwrap! (get-reward-details reward-id) err-not-found))
      (project (unwrap! (get-project-details (get project-id reward)) err-not-found))
    )
    (asserts! (is-eq tx-sender (get recipient reward)) err-unauthorized)
    (asserts! (not (get claimed reward)) err-already-claimed)
    (asserts! (is-eq (get status project) status-verified) err-milestone-not-verified)
    
    (try! (as-contract (stx-transfer? (get amount reward) tx-sender (get recipient reward))))
    
    (map-set rewards
      { reward-id: reward-id }
      (merge reward {
        claimed: true,
        claim-block: stacks-block-height
      }))
    
    (ok (get amount reward))
  )
)

;; Update project status
(define-public (update-project-status (project-id uint) (new-status uint))
  (let
    (
      (project (unwrap! (get-project-details project-id) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    
    (ok (map-set projects
      { project-id: project-id }
      (merge project {
        status: new-status,
        last-update-block: stacks-block-height
      })))
  )
)

;; Update base reward amount
(define-public (update-base-reward-amount (new-amount uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set base-reward-amount new-amount))
  )
)

;; Update reward multiplier
(define-public (update-reward-multiplier (new-multiplier uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set reward-multiplier new-multiplier))
  )
)

;; Update minimum requirements
(define-public (update-minimum-uptime (new-minimum uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (<= new-minimum u100) err-invalid-percentage)
    (ok (var-set minimum-uptime-percentage new-minimum))
  )
)

(define-public (update-minimum-energy-output (new-minimum uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (var-set minimum-energy-output new-minimum))
  )
)

;; Helper function to calculate sustainability score
(define-private (calculate-sustainability-score (uptime uint) (energy uint) (capacity uint))
  (let
    (
      (uptime-score (/ (* uptime u50) u100))  ;; 50% weight for uptime
      (capacity-utilization (if (> capacity u0)
                              (/ (* energy u100) capacity)
                              u0))
      (energy-score (/ (* capacity-utilization u50) u100))  ;; 50% weight for energy
      (total-score (+ uptime-score energy-score))
    )
    (if (> total-score u100) u100 total-score)
  )
)

;; Get total rewards earned for a project
(define-read-only (get-total-rewards-earned (project-id uint))
  (get count (get-project-reward-count project-id))
)

;; title: village-electrification-rewards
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

