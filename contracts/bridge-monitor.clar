;; title: bridge-monitor
;; version: 1.0.0
;; summary: Infrastructure monitoring system for bridge safety and maintenance
;; description: Monitor structural sensors, detect anomalies, assess safety risks, schedule inspections, and coordinate maintenance

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-unauthorized (err u202))
(define-constant err-invalid-status (err u203))
(define-constant err-invalid-reading (err u204))
(define-constant err-already-exists (err u205))
(define-constant err-threshold-exceeded (err u206))
(define-constant err-invalid-severity (err u207))
(define-constant err-maintenance-incomplete (err u208))
(define-constant err-inspection-overdue (err u209))

;; Data Variables
(define-data-var bridge-id-nonce uint u0)
(define-data-var sensor-id-nonce uint u0)
(define-data-var reading-id-nonce uint u0)
(define-data-var anomaly-id-nonce uint u0)
(define-data-var inspection-id-nonce uint u0)
(define-data-var maintenance-id-nonce uint u0)

;; Data Maps
(define-map bridges
  { bridge-id: uint }
  {
    name: (string-ascii 100),
    location: (string-ascii 150),
    bridge-type: (string-ascii 50),
    construction-year: uint,
    status: (string-ascii 20),
    risk-score: uint,
    last-inspection: uint,
    next-inspection-due: uint,
    administrator: principal,
    registered-at: uint
  }
)

(define-map sensors
  { sensor-id: uint }
  {
    bridge-id: uint,
    sensor-type: (string-ascii 50),
    location-description: (string-ascii 100),
    unit-of-measurement: (string-ascii 20),
    threshold-min: uint,
    threshold-max: uint,
    status: (string-ascii 20),
    installed-at: uint
  }
)

(define-map sensor-readings
  { reading-id: uint }
  {
    sensor-id: uint,
    value: uint,
    timestamp: uint,
    anomaly-detected: bool,
    recorded-by: principal
  }
)

(define-map anomalies
  { anomaly-id: uint }
  {
    bridge-id: uint,
    sensor-id: (optional uint),
    anomaly-type: (string-ascii 50),
    severity: (string-ascii 20),
    description: (string-ascii 200),
    detected-at: uint,
    resolved: bool,
    resolved-at: (optional uint)
  }
)

(define-map inspections
  { inspection-id: uint }
  {
    bridge-id: uint,
    inspector: principal,
    inspection-type: (string-ascii 50),
    findings: (string-ascii 300),
    safety-rating: uint,
    recommendations: (string-ascii 200),
    completed-at: uint,
    next-inspection-due: uint
  }
)

(define-map maintenance-orders
  { maintenance-id: uint }
  {
    bridge-id: uint,
    work-type: (string-ascii 100),
    description: (string-ascii 200),
    priority: (string-ascii 20),
    assigned-contractor: principal,
    scheduled-start: uint,
    scheduled-completion: uint,
    status: (string-ascii 20),
    completed-at: (optional uint)
  }
)

(define-map authorized-inspectors
  { inspector: principal }
  { authorized: bool, certification: (string-ascii 100) }
)

;; Private Functions
(define-private (is-bridge-administrator (bridge-id uint) (caller principal))
  (match (map-get? bridges { bridge-id: bridge-id })
    bridge (is-eq (get administrator bridge) caller)
    false
  )
)

(define-private (is-authorized-inspector (caller principal))
  (default-to false (get authorized (map-get? authorized-inspectors { inspector: caller })))
)

(define-private (is-reading-within-threshold (sensor-id uint) (value uint))
  (match (map-get? sensors { sensor-id: sensor-id })
    sensor (and 
      (>= value (get threshold-min sensor))
      (<= value (get threshold-max sensor))
    )
    false
  )
)

(define-private (calculate-risk-score (anomaly-count uint) (days-since-inspection uint))
  (+ anomaly-count (/ days-since-inspection u30))
)

(define-private (update-bridge-risk-score (bridge-id uint) (new-score uint))
  (match (map-get? bridges { bridge-id: bridge-id })
    bridge (map-set bridges { bridge-id: bridge-id }
      (merge bridge { risk-score: new-score })
    )
    false
  )
)

;; Public Functions

;; Register a new bridge
(define-public (register-bridge (name (string-ascii 100)) (location (string-ascii 150)) (bridge-type (string-ascii 50)) (construction-year uint))
  (let
    (
      (new-bridge-id (+ (var-get bridge-id-nonce) u1))
    )
    (map-set bridges
      { bridge-id: new-bridge-id }
      {
        name: name,
        location: location,
        bridge-type: bridge-type,
        construction-year: construction-year,
        status: "operational",
        risk-score: u0,
        last-inspection: u0,
        next-inspection-due: (+ block-height u4320),
        administrator: tx-sender,
        registered-at: block-height
      }
    )
    (var-set bridge-id-nonce new-bridge-id)
    (ok new-bridge-id)
  )
)

;; Install a sensor on a bridge
(define-public (install-sensor (bridge-id uint) (sensor-type (string-ascii 50)) (location-desc (string-ascii 100)) (unit (string-ascii 20)) (threshold-min uint) (threshold-max uint))
  (let
    (
      (new-sensor-id (+ (var-get sensor-id-nonce) u1))
      (bridge (unwrap! (map-get? bridges { bridge-id: bridge-id }) err-not-found))
    )
    (asserts! (is-bridge-administrator bridge-id tx-sender) err-unauthorized)
    
    (map-set sensors
      { sensor-id: new-sensor-id }
      {
        bridge-id: bridge-id,
        sensor-type: sensor-type,
        location-description: location-desc,
        unit-of-measurement: unit,
        threshold-min: threshold-min,
        threshold-max: threshold-max,
        status: "active",
        installed-at: block-height
      }
    )
    (var-set sensor-id-nonce new-sensor-id)
    (ok new-sensor-id)
  )
)

;; Record a sensor reading
(define-public (record-sensor-reading (sensor-id uint) (value uint))
  (let
    (
      (new-reading-id (+ (var-get reading-id-nonce) u1))
      (sensor (unwrap! (map-get? sensors { sensor-id: sensor-id }) err-not-found))
      (within-threshold (is-reading-within-threshold sensor-id value))
    )
    (map-set sensor-readings
      { reading-id: new-reading-id }
      {
        sensor-id: sensor-id,
        value: value,
        timestamp: block-height,
        anomaly-detected: (not within-threshold),
        recorded-by: tx-sender
      }
    )
    (var-set reading-id-nonce new-reading-id)
    (ok { reading-id: new-reading-id, anomaly: (not within-threshold) })
  )
)

;; Report an anomaly
(define-public (report-anomaly (bridge-id uint) (sensor-id-opt (optional uint)) (anomaly-type (string-ascii 50)) (severity (string-ascii 20)) (description (string-ascii 200)))
  (let
    (
      (new-anomaly-id (+ (var-get anomaly-id-nonce) u1))
      (bridge (unwrap! (map-get? bridges { bridge-id: bridge-id }) err-not-found))
    )
    (asserts! (or (is-bridge-administrator bridge-id tx-sender) (is-authorized-inspector tx-sender)) err-unauthorized)
    
    (map-set anomalies
      { anomaly-id: new-anomaly-id }
      {
        bridge-id: bridge-id,
        sensor-id: sensor-id-opt,
        anomaly-type: anomaly-type,
        severity: severity,
        description: description,
        detected-at: block-height,
        resolved: false,
        resolved-at: none
      }
    )
    (var-set anomaly-id-nonce new-anomaly-id)
    (ok new-anomaly-id)
  )
)

;; Resolve an anomaly
(define-public (resolve-anomaly (anomaly-id uint))
  (let
    (
      (anomaly (unwrap! (map-get? anomalies { anomaly-id: anomaly-id }) err-not-found))
    )
    (asserts! (is-bridge-administrator (get bridge-id anomaly) tx-sender) err-unauthorized)
    (asserts! (not (get resolved anomaly)) err-invalid-status)
    
    (map-set anomalies
      { anomaly-id: anomaly-id }
      (merge anomaly {
        resolved: true,
        resolved-at: (some block-height)
      })
    )
    (ok true)
  )
)

;; Conduct an inspection
(define-public (conduct-inspection (bridge-id uint) (inspection-type (string-ascii 50)) (findings (string-ascii 300)) (safety-rating uint) (recommendations (string-ascii 200)))
  (let
    (
      (new-inspection-id (+ (var-get inspection-id-nonce) u1))
      (bridge (unwrap! (map-get? bridges { bridge-id: bridge-id }) err-not-found))
      (next-due (+ block-height u4320))
    )
    (asserts! (is-authorized-inspector tx-sender) err-unauthorized)
    (asserts! (<= safety-rating u100) err-invalid-reading)
    
    (map-set inspections
      { inspection-id: new-inspection-id }
      {
        bridge-id: bridge-id,
        inspector: tx-sender,
        inspection-type: inspection-type,
        findings: findings,
        safety-rating: safety-rating,
        recommendations: recommendations,
        completed-at: block-height,
        next-inspection-due: next-due
      }
    )
    (map-set bridges
      { bridge-id: bridge-id }
      (merge bridge {
        last-inspection: block-height,
        next-inspection-due: next-due,
        risk-score: (- u100 safety-rating)
      })
    )
    (var-set inspection-id-nonce new-inspection-id)
    (ok new-inspection-id)
  )
)

;; Schedule maintenance
(define-public (schedule-maintenance (bridge-id uint) (work-type (string-ascii 100)) (description (string-ascii 200)) (priority (string-ascii 20)) (contractor principal) (scheduled-start uint) (scheduled-completion uint))
  (let
    (
      (new-maintenance-id (+ (var-get maintenance-id-nonce) u1))
      (bridge (unwrap! (map-get? bridges { bridge-id: bridge-id }) err-not-found))
    )
    (asserts! (is-bridge-administrator bridge-id tx-sender) err-unauthorized)
    
    (map-set maintenance-orders
      { maintenance-id: new-maintenance-id }
      {
        bridge-id: bridge-id,
        work-type: work-type,
        description: description,
        priority: priority,
        assigned-contractor: contractor,
        scheduled-start: scheduled-start,
        scheduled-completion: scheduled-completion,
        status: "scheduled",
        completed-at: none
      }
    )
    (var-set maintenance-id-nonce new-maintenance-id)
    (ok new-maintenance-id)
  )
)

;; Complete maintenance
(define-public (complete-maintenance (maintenance-id uint))
  (let
    (
      (maintenance (unwrap! (map-get? maintenance-orders { maintenance-id: maintenance-id }) err-not-found))
    )
    (asserts! (or 
      (is-eq tx-sender (get assigned-contractor maintenance))
      (is-bridge-administrator (get bridge-id maintenance) tx-sender)
    ) err-unauthorized)
    (asserts! (is-eq (get status maintenance) "scheduled") err-invalid-status)
    
    (map-set maintenance-orders
      { maintenance-id: maintenance-id }
      (merge maintenance {
        status: "completed",
        completed-at: (some block-height)
      })
    )
    (ok true)
  )
)

;; Update bridge status
(define-public (update-bridge-status (bridge-id uint) (new-status (string-ascii 20)))
  (let
    (
      (bridge (unwrap! (map-get? bridges { bridge-id: bridge-id }) err-not-found))
    )
    (asserts! (is-bridge-administrator bridge-id tx-sender) err-unauthorized)
    
    (map-set bridges
      { bridge-id: bridge-id }
      (merge bridge { status: new-status })
    )
    (ok true)
  )
)

;; Authorize inspector
(define-public (authorize-inspector (inspector principal) (certification (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set authorized-inspectors
      { inspector: inspector }
      { authorized: true, certification: certification }
    )
    (ok true)
  )
)

;; Revoke inspector authorization
(define-public (revoke-inspector (inspector principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-delete authorized-inspectors { inspector: inspector })
    (ok true)
  )
)

;; Read-Only Functions

;; Get bridge details
(define-read-only (get-bridge (bridge-id uint))
  (map-get? bridges { bridge-id: bridge-id })
)

;; Get sensor details
(define-read-only (get-sensor (sensor-id uint))
  (map-get? sensors { sensor-id: sensor-id })
)

;; Get sensor reading
(define-read-only (get-reading (reading-id uint))
  (map-get? sensor-readings { reading-id: reading-id })
)

;; Get anomaly details
(define-read-only (get-anomaly (anomaly-id uint))
  (map-get? anomalies { anomaly-id: anomaly-id })
)

;; Get inspection details
(define-read-only (get-inspection (inspection-id uint))
  (map-get? inspections { inspection-id: inspection-id })
)

;; Get maintenance order
(define-read-only (get-maintenance (maintenance-id uint))
  (map-get? maintenance-orders { maintenance-id: maintenance-id })
)

;; Check if inspector is authorized
(define-read-only (is-inspector-authorized (inspector principal))
  (is-authorized-inspector inspector)
)

;; Get bridge risk assessment
(define-read-only (get-bridge-risk-assessment (bridge-id uint))
  (match (map-get? bridges { bridge-id: bridge-id })
    bridge (ok {
      risk-score: (get risk-score bridge),
      status: (get status bridge),
      last-inspection: (get last-inspection bridge),
      next-inspection-due: (get next-inspection-due bridge)
    })
    err-not-found
  )
)

;; Check if inspection is overdue
(define-read-only (is-inspection-overdue (bridge-id uint))
  (match (map-get? bridges { bridge-id: bridge-id })
    bridge (ok (> block-height (get next-inspection-due bridge)))
    err-not-found
  )
)

;; Get bridge status
(define-read-only (get-bridge-status (bridge-id uint))
  (match (map-get? bridges { bridge-id: bridge-id })
    bridge (ok (get status bridge))
    err-not-found
  )
)

