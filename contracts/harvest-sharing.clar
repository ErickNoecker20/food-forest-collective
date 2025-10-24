;; Harvest Sharing Contract
;; Coordinates fair harvest sharing among food forest contributors based on
;; labor contributions and community needs

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-already-claimed (err u106))
(define-constant err-not-scheduled (err u107))

;; Data Variables
(define-data-var contribution-counter uint u0)
(define-data-var harvest-counter uint u0)
(define-data-var season-counter uint u0)
(define-data-var claim-counter uint u0)

;; Data Maps

;; Member contributions tracking
(define-map contributions
  { contribution-id: uint }
  {
    member: principal,
    hours: uint,
    activity: (string-ascii 200),
    recorded-by: principal,
    recorded-at: uint,
    season-id: uint
  }
)

;; Member total hours per season
(define-map member-season-hours
  { member: principal, season-id: uint }
  { total-hours: uint }
)

;; Season definitions
(define-map seasons
  { season-id: uint }
  {
    name: (string-ascii 50),
    start-date: uint,
    end-date: uint,
    total-hours: uint,
    active: bool
  }
)

;; Harvest events
(define-map harvests
  { harvest-id: uint }
  {
    season-id: uint,
    crop-type: (string-ascii 50),
    total-quantity: uint,
    unit: (string-ascii 20),
    harvest-date: uint,
    scheduled-by: principal,
    distributed: bool
  }
)

;; Harvest claims by members
(define-map claims
  { claim-id: uint }
  {
    harvest-id: uint,
    member: principal,
    quantity: uint,
    claimed-at: uint
  }
)

;; Track claimed amounts per harvest per member
(define-map member-harvest-claims
  { harvest-id: uint, member: principal }
  { quantity: uint, claimed: bool }
)

;; Community program distributions
(define-map surplus-distributions
  { harvest-id: uint, program-name: (string-ascii 100) }
  {
    quantity: uint,
    distributed-by: principal,
    distributed-at: uint,
    notes: (string-ascii 200)
  }
)

;; Member profiles
(define-map members
  { member: principal }
  {
    name: (string-ascii 100),
    total-lifetime-hours: uint,
    total-lifetime-harvests: uint,
    joined-at: uint,
    active: bool
  }
)

;; Read-only functions

(define-read-only (get-contribution (contribution-id uint))
  (map-get? contributions { contribution-id: contribution-id })
)

(define-read-only (get-member-season-hours (member principal) (season-id uint))
  (default-to 
    { total-hours: u0 }
    (map-get? member-season-hours { member: member, season-id: season-id })
  )
)

(define-read-only (get-season (season-id uint))
  (map-get? seasons { season-id: season-id })
)

(define-read-only (get-harvest (harvest-id uint))
  (map-get? harvests { harvest-id: harvest-id })
)

(define-read-only (get-claim (claim-id uint))
  (map-get? claims { claim-id: claim-id })
)

(define-read-only (get-member-harvest-claim (harvest-id uint) (member principal))
  (map-get? member-harvest-claims { harvest-id: harvest-id, member: member })
)

(define-read-only (get-member (member principal))
  (map-get? members { member: member })
)

(define-read-only (get-surplus-distribution (harvest-id uint) (program-name (string-ascii 100)))
  (map-get? surplus-distributions { harvest-id: harvest-id, program-name: program-name })
)

(define-read-only (get-contribution-counter)
  (var-get contribution-counter)
)

(define-read-only (get-harvest-counter)
  (var-get harvest-counter)
)

(define-read-only (get-season-counter)
  (var-get season-counter)
)

;; Calculate harvest entitlement based on contributions
(define-read-only (calculate-entitlement (member principal) (harvest-id uint))
  (let
    (
      (harvest (unwrap! (get-harvest harvest-id) (err err-not-found)))
      (season-id (get season-id harvest))
      (season (unwrap! (get-season season-id) (err err-not-found)))
      (member-hours (get total-hours (get-member-season-hours member season-id)))
      (total-season-hours (get total-hours season))
      (total-quantity (get total-quantity harvest))
    )
    (if (is-eq total-season-hours u0)
      (ok u0)
      (ok (/ (* member-hours total-quantity) total-season-hours))
    )
  )
)

;; Public functions

;; Register as a member
(define-public (register-member (name (string-ascii 100)))
  (begin
    (asserts! (is-none (map-get? members { member: tx-sender })) err-already-exists)
    (asserts! (> (len name) u0) err-invalid-input)
    
    (map-set members
      { member: tx-sender }
      {
        name: name,
        total-lifetime-hours: u0,
        total-lifetime-harvests: u0,
        joined-at: stacks-block-height,
        active: true
      }
    )
    (ok true)
  )
)

;; Create a new season
(define-public (create-season 
    (name (string-ascii 50)) 
    (start-date uint) 
    (end-date uint))
  (let
    (
      (new-season-id (+ (var-get season-counter) u1))
    )
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (< start-date end-date) err-invalid-input)
    
    (map-set seasons
      { season-id: new-season-id }
      {
        name: name,
        start-date: start-date,
        end-date: end-date,
        total-hours: u0,
        active: true
      }
    )
    (var-set season-counter new-season-id)
    (ok new-season-id)
  )
)

;; Record labor contribution
(define-public (record-contribution 
    (member principal) 
    (hours uint) 
    (activity (string-ascii 200))
    (season-id uint))
  (let
    (
      (new-contribution-id (+ (var-get contribution-counter) u1))
      (season (unwrap! (get-season season-id) err-not-found))
      (current-member-hours (get total-hours (get-member-season-hours member season-id)))
      (current-season-hours (get total-hours season))
      (member-data (unwrap! (get-member member) err-not-found))
    )
    (asserts! (get active season) err-invalid-input)
    (asserts! (> hours u0) err-invalid-input)
    (asserts! (> (len activity) u0) err-invalid-input)
    
    ;; Update contribution record
    (map-set contributions
      { contribution-id: new-contribution-id }
      {
        member: member,
        hours: hours,
        activity: activity,
        recorded-by: tx-sender,
        recorded-at: stacks-block-height,
        season-id: season-id
      }
    )
    
    ;; Update member season hours
    (map-set member-season-hours
      { member: member, season-id: season-id }
      { total-hours: (+ current-member-hours hours) }
    )
    
    ;; Update season total hours
    (map-set seasons
      { season-id: season-id }
      (merge season { total-hours: (+ current-season-hours hours) })
    )
    
    ;; Update member lifetime hours
    (map-set members
      { member: member }
      (merge member-data { 
        total-lifetime-hours: (+ (get total-lifetime-hours member-data) hours) 
      })
    )
    
    (var-set contribution-counter new-contribution-id)
    (ok new-contribution-id)
  )
)

;; Schedule a harvest
(define-public (schedule-harvest
    (season-id uint)
    (crop-type (string-ascii 50))
    (total-quantity uint)
    (unit (string-ascii 20))
    (harvest-date uint))
  (let
    (
      (new-harvest-id (+ (var-get harvest-counter) u1))
      (season (unwrap! (get-season season-id) err-not-found))
    )
    (asserts! (get active season) err-invalid-input)
    (asserts! (> total-quantity u0) err-invalid-input)
    (asserts! (> (len crop-type) u0) err-invalid-input)
    
    (map-set harvests
      { harvest-id: new-harvest-id }
      {
        season-id: season-id,
        crop-type: crop-type,
        total-quantity: total-quantity,
        unit: unit,
        harvest-date: harvest-date,
        scheduled-by: tx-sender,
        distributed: false
      }
    )
    (var-set harvest-counter new-harvest-id)
    (ok new-harvest-id)
  )
)

;; Claim harvest share
(define-public (claim-harvest (harvest-id uint))
  (let
    (
      (harvest (unwrap! (get-harvest harvest-id) err-not-found))
      (entitlement (unwrap! (calculate-entitlement tx-sender harvest-id) err-invalid-input))
      (existing-claim (get-member-harvest-claim harvest-id tx-sender))
      (new-claim-id (+ (var-get claim-counter) u1))
      (member-data (unwrap! (get-member tx-sender) err-not-found))
    )
    (asserts! (is-none existing-claim) err-already-claimed)
    (asserts! (> entitlement u0) err-insufficient-balance)
    
    ;; Record claim
    (map-set claims
      { claim-id: new-claim-id }
      {
        harvest-id: harvest-id,
        member: tx-sender,
        quantity: entitlement,
        claimed-at: stacks-block-height
      }
    )
    
    ;; Mark as claimed
    (map-set member-harvest-claims
      { harvest-id: harvest-id, member: tx-sender }
      { quantity: entitlement, claimed: true }
    )
    
    ;; Update member lifetime harvests
    (map-set members
      { member: tx-sender }
      (merge member-data { 
        total-lifetime-harvests: (+ (get total-lifetime-harvests member-data) u1) 
      })
    )
    
    (var-set claim-counter new-claim-id)
    (ok entitlement)
  )
)

;; Distribute surplus to community programs
(define-public (distribute-surplus
    (harvest-id uint)
    (program-name (string-ascii 100))
    (quantity uint)
    (notes (string-ascii 200)))
  (let
    (
      (harvest (unwrap! (get-harvest harvest-id) err-not-found))
    )
    (asserts! (is-eq (get scheduled-by harvest) tx-sender) err-unauthorized)
    (asserts! (> quantity u0) err-invalid-input)
    (asserts! (> (len program-name) u0) err-invalid-input)
    
    (map-set surplus-distributions
      { harvest-id: harvest-id, program-name: program-name }
      {
        quantity: quantity,
        distributed-by: tx-sender,
        distributed-at: stacks-block-height,
        notes: notes
      }
    )
    (ok true)
  )
)

;; Mark harvest as fully distributed
(define-public (mark-harvest-distributed (harvest-id uint))
  (let
    (
      (harvest (unwrap! (get-harvest harvest-id) err-not-found))
    )
    (asserts! (is-eq (get scheduled-by harvest) tx-sender) err-unauthorized)
    
    (map-set harvests
      { harvest-id: harvest-id }
      (merge harvest { distributed: true })
    )
    (ok true)
  )
)

;; Close a season
(define-public (close-season (season-id uint))
  (let
    (
      (season (unwrap! (get-season season-id) err-not-found))
    )
    (asserts! (is-eq contract-owner tx-sender) err-owner-only)
    
    (map-set seasons
      { season-id: season-id }
      (merge season { active: false })
    )
    (ok true)
  )
)

