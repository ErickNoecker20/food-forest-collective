;; Forest Management Contract
;; Manages food forest development including planting schedules, maintenance tasks,
;; and ecosystem health monitoring for the food forest collective

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-inactive-zone (err u105))

;; Data Variables
(define-data-var zone-counter uint u0)
(define-data-var task-counter uint u0)
(define-data-var volunteer-counter uint u0)
(define-data-var resource-counter uint u0)

;; Data Maps

;; Planting zones with metadata
(define-map zones
  { zone-id: uint }
  {
    name: (string-ascii 100),
    area-sqm: uint,
    description: (string-ascii 500),
    manager: principal,
    active: bool,
    created-at: uint
  }
)

;; Zone health metrics
(define-map zone-health
  { zone-id: uint, metric-type: (string-ascii 50) }
  {
    value: uint,
    recorded-by: principal,
    recorded-at: uint,
    notes: (string-ascii 200)
  }
)

;; Maintenance tasks
(define-map tasks
  { task-id: uint }
  {
    zone-id: uint,
    task-type: (string-ascii 50),
    description: (string-ascii 300),
    priority: uint,
    assigned-to: (optional principal),
    created-by: principal,
    status: (string-ascii 20),
    scheduled-date: uint,
    completed-date: (optional uint)
  }
)

;; Volunteer registrations
(define-map volunteers
  { volunteer-id: uint }
  {
    address: principal,
    name: (string-ascii 100),
    total-hours: uint,
    skills: (string-ascii 200),
    active: bool,
    joined-at: uint
  }
)

;; Volunteer index by address
(define-map volunteer-by-address
  { address: principal }
  { volunteer-id: uint }
)

;; Work party events
(define-map work-parties
  { zone-id: uint, date: uint }
  {
    description: (string-ascii 300),
    coordinator: principal,
    participant-count: uint,
    total-hours: uint
  }
)

;; Resource allocations
(define-map resources
  { resource-id: uint }
  {
    zone-id: uint,
    resource-type: (string-ascii 50),
    quantity: uint,
    unit: (string-ascii 20),
    allocated-by: principal,
    allocated-at: uint,
    notes: (string-ascii 200)
  }
)

;; Read-only functions

(define-read-only (get-zone (zone-id uint))
  (map-get? zones { zone-id: zone-id })
)

(define-read-only (get-zone-health (zone-id uint) (metric-type (string-ascii 50)))
  (map-get? zone-health { zone-id: zone-id, metric-type: metric-type })
)

(define-read-only (get-task (task-id uint))
  (map-get? tasks { task-id: task-id })
)

(define-read-only (get-volunteer (volunteer-id uint))
  (map-get? volunteers { volunteer-id: volunteer-id })
)

(define-read-only (get-volunteer-by-address (address principal))
  (match (map-get? volunteer-by-address { address: address })
    entry (map-get? volunteers { volunteer-id: (get volunteer-id entry) })
    none
  )
)

(define-read-only (get-work-party (zone-id uint) (date uint))
  (map-get? work-parties { zone-id: zone-id, date: date })
)

(define-read-only (get-resource (resource-id uint))
  (map-get? resources { resource-id: resource-id })
)

(define-read-only (get-zone-counter)
  (var-get zone-counter)
)

(define-read-only (get-task-counter)
  (var-get task-counter)
)

;; Public functions

;; Register a new planting zone
(define-public (register-zone (name (string-ascii 100)) (area-sqm uint) (description (string-ascii 500)))
  (let
    (
      (new-zone-id (+ (var-get zone-counter) u1))
    )
    (asserts! (> (len name) u0) err-invalid-input)
    (asserts! (> area-sqm u0) err-invalid-input)
    
    (map-set zones
      { zone-id: new-zone-id }
      {
        name: name,
        area-sqm: area-sqm,
        description: description,
        manager: tx-sender,
        active: true,
        created-at: stacks-block-height
      }
    )
    (var-set zone-counter new-zone-id)
    (ok new-zone-id)
  )
)

;; Record ecosystem health metrics
(define-public (record-health-metric 
    (zone-id uint) 
    (metric-type (string-ascii 50)) 
    (value uint) 
    (notes (string-ascii 200)))
  (let
    (
      (zone (unwrap! (get-zone zone-id) err-not-found))
    )
    (asserts! (get active zone) err-inactive-zone)
    (asserts! (> (len metric-type) u0) err-invalid-input)
    
    (map-set zone-health
      { zone-id: zone-id, metric-type: metric-type }
      {
        value: value,
        recorded-by: tx-sender,
        recorded-at: stacks-block-height,
        notes: notes
      }
    )
    (ok true)
  )
)

;; Create a maintenance task
(define-public (create-task 
    (zone-id uint) 
    (task-type (string-ascii 50)) 
    (description (string-ascii 300))
    (priority uint)
    (scheduled-date uint))
  (let
    (
      (zone (unwrap! (get-zone zone-id) err-not-found))
      (new-task-id (+ (var-get task-counter) u1))
    )
    (asserts! (get active zone) err-inactive-zone)
    (asserts! (> (len task-type) u0) err-invalid-input)
    (asserts! (<= priority u5) err-invalid-input)
    
    (map-set tasks
      { task-id: new-task-id }
      {
        zone-id: zone-id,
        task-type: task-type,
        description: description,
        priority: priority,
        assigned-to: none,
        created-by: tx-sender,
        status: "pending",
        scheduled-date: scheduled-date,
        completed-date: none
      }
    )
    (var-set task-counter new-task-id)
    (ok new-task-id)
  )
)

;; Assign task to volunteer
(define-public (assign-task (task-id uint) (volunteer principal))
  (let
    (
      (task (unwrap! (get-task task-id) err-not-found))
    )
    (asserts! (is-eq (get created-by task) tx-sender) err-unauthorized)
    (asserts! (is-eq (get status task) "pending") err-invalid-input)
    
    (map-set tasks
      { task-id: task-id }
      (merge task { assigned-to: (some volunteer), status: "assigned" })
    )
    (ok true)
  )
)

;; Complete a task
(define-public (complete-task (task-id uint))
  (let
    (
      (task (unwrap! (get-task task-id) err-not-found))
    )
    (asserts! 
      (or 
        (is-eq (some tx-sender) (get assigned-to task))
        (is-eq tx-sender (get created-by task))
      ) 
      err-unauthorized
    )
    
    (map-set tasks
      { task-id: task-id }
      (merge task { 
        status: "completed", 
        completed-date: (some stacks-block-height) 
      })
    )
    (ok true)
  )
)

;; Register a volunteer
(define-public (register-volunteer (name (string-ascii 100)) (skills (string-ascii 200)))
  (let
    (
      (new-volunteer-id (+ (var-get volunteer-counter) u1))
    )
    (asserts! (is-none (map-get? volunteer-by-address { address: tx-sender })) err-already-exists)
    (asserts! (> (len name) u0) err-invalid-input)
    
    (map-set volunteers
      { volunteer-id: new-volunteer-id }
      {
        address: tx-sender,
        name: name,
        total-hours: u0,
        skills: skills,
        active: true,
        joined-at: stacks-block-height
      }
    )
    (map-set volunteer-by-address
      { address: tx-sender }
      { volunteer-id: new-volunteer-id }
    )
    (var-set volunteer-counter new-volunteer-id)
    (ok new-volunteer-id)
  )
)

;; Schedule work party
(define-public (schedule-work-party 
    (zone-id uint) 
    (date uint) 
    (description (string-ascii 300)))
  (let
    (
      (zone (unwrap! (get-zone zone-id) err-not-found))
    )
    (asserts! (get active zone) err-inactive-zone)
    (asserts! (> (len description) u0) err-invalid-input)
    
    (map-set work-parties
      { zone-id: zone-id, date: date }
      {
        description: description,
        coordinator: tx-sender,
        participant-count: u0,
        total-hours: u0
      }
    )
    (ok true)
  )
)

;; Allocate resources to zone
(define-public (allocate-resource
    (zone-id uint)
    (resource-type (string-ascii 50))
    (quantity uint)
    (unit (string-ascii 20))
    (notes (string-ascii 200)))
  (let
    (
      (zone (unwrap! (get-zone zone-id) err-not-found))
      (new-resource-id (+ (var-get resource-counter) u1))
    )
    (asserts! (get active zone) err-inactive-zone)
    (asserts! (> quantity u0) err-invalid-input)
    
    (map-set resources
      { resource-id: new-resource-id }
      {
        zone-id: zone-id,
        resource-type: resource-type,
        quantity: quantity,
        unit: unit,
        allocated-by: tx-sender,
        allocated-at: stacks-block-height,
        notes: notes
      }
    )
    (var-set resource-counter new-resource-id)
    (ok new-resource-id)
  )
)

;; Deactivate zone
(define-public (deactivate-zone (zone-id uint))
  (let
    (
      (zone (unwrap! (get-zone zone-id) err-not-found))
    )
    (asserts! (is-eq (get manager zone) tx-sender) err-unauthorized)
    
    (map-set zones
      { zone-id: zone-id }
      (merge zone { active: false })
    )
    (ok true)
  )
)

