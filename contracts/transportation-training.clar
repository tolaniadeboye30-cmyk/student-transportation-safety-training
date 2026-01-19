(define-map driver-records
  { driver-id: uint }
  {
    driver-principal: principal,
    certification-level: (string-ascii 30),
    certification-date: uint,
    expiration-date: uint,
    endorsements: (string-ascii 100),
    status: (string-ascii 20)
  }
)

(define-map emergency-procedures
  { procedure-id: uint }
  {
    driver-id: uint,
    procedure-type: (string-ascii 50),
    description: (string-ascii 200),
    last-training: uint,
    proficiency-level: (string-ascii 20)
  }
)

(define-map behavioral-management
  { behavior-id: uint }
  {
    driver-id: uint,
    incident-date: uint,
    incident-type: (string-ascii 50),
    severity: (string-ascii 10),
    action-taken: (string-ascii 100),
    resolved: bool
  }
)

(define-map compliance-tracking
  { compliance-id: uint }
  {
    driver-id: uint,
    requirement-type: (string-ascii 50),
    due-date: uint,
    completion-date: uint,
    status: (string-ascii 20),
    documentation-provided: bool
  }
)

(define-map training-records
  { training-id: uint }
  {
    driver-id: uint,
    training-type: (string-ascii 50),
    training-date: uint,
    trainer-principal: principal,
    duration-hours: uint,
    passed: bool
  }
)

(define-map district-compliance-status
  { district-id: uint }
  {
    total-drivers: uint,
    certified-drivers: uint,
    compliance-rate: uint,
    incident-count: uint,
    last-audit-date: uint
  }
)

(define-constant CERTIFICATION-COMMERCIAL "commercial")
(define-constant CERTIFICATION-SCHOOL "school-bus")
(define-constant STATUS-ACTIVE "active")
(define-constant STATUS-SUSPENDED "suspended")
(define-constant STATUS-EXPIRED "expired")
(define-constant SEVERITY-LOW "low")
(define-constant SEVERITY-HIGH "high")

(define-public (register-driver
  (driver-id uint)
  (driver-principal principal)
  (certification-level (string-ascii 30))
  (cert-date uint)
  (exp-date uint)
)
  (begin
    (map-set driver-records
      { driver-id: driver-id }
      {
        driver-principal: driver-principal,
        certification-level: certification-level,
        certification-date: cert-date,
        expiration-date: exp-date,
        endorsements: "",
        status: STATUS-ACTIVE
      }
    )
    (ok true)
  )
)

(define-public (record-emergency-procedure
  (procedure-id uint)
  (driver-id uint)
  (procedure-type (string-ascii 50))
  (description (string-ascii 200))
)
  (begin
    (map-set emergency-procedures
      { procedure-id: procedure-id }
      {
        driver-id: driver-id,
        procedure-type: procedure-type,
        description: description,
        last-training: u0,
        proficiency-level: "basic"
      }
    )
    (ok true)
  )
)

(define-public (log-behavior-incident
  (behavior-id uint)
  (driver-id uint)
  (incident-type (string-ascii 50))
  (severity (string-ascii 10))
  (action-taken (string-ascii 100))
)
  (begin
    (map-set behavioral-management
      { behavior-id: behavior-id }
      {
        driver-id: driver-id,
        incident-date: u0,
        incident-type: incident-type,
        severity: severity,
        action-taken: action-taken,
        resolved: false
      }
    )
    (ok true)
  )
)

(define-public (track-compliance
  (compliance-id uint)
  (driver-id uint)
  (requirement-type (string-ascii 50))
  (due-date uint)
)
  (begin
    (map-set compliance-tracking
      { compliance-id: compliance-id }
      {
        driver-id: driver-id,
        requirement-type: requirement-type,
        due-date: due-date,
        completion-date: u0,
        status: "pending",
        documentation-provided: false
      }
    )
    (ok true)
  )
)

(define-public (complete-compliance
  (compliance-id uint)
  (completion-date uint)
)
  (let ((current-compliance (map-get? compliance-tracking { compliance-id: compliance-id })))
    (match current-compliance
      compliance (begin
        (map-set compliance-tracking
          { compliance-id: compliance-id }
          (merge compliance {
            completion-date: completion-date,
            status: "completed",
            documentation-provided: true
          })
        )
        (ok true)
      )
      (err u404)
    )
  )
)

(define-public (record-training
  (training-id uint)
  (driver-id uint)
  (training-type (string-ascii 50))
  (trainer-principal principal)
  (duration-hours uint)
  (passed bool)
)
  (begin
    (map-set training-records
      { training-id: training-id }
      {
        driver-id: driver-id,
        training-type: training-type,
        training-date: u0,
        trainer-principal: trainer-principal,
        duration-hours: duration-hours,
        passed: passed
      }
    )
    (ok true)
  )
)

(define-public (update-district-status
  (district-id uint)
  (total-drivers uint)
  (certified-drivers uint)
  (compliance-rate uint)
  (incident-count uint)
)
  (begin
    (map-set district-compliance-status
      { district-id: district-id }
      {
        total-drivers: total-drivers,
        certified-drivers: certified-drivers,
        compliance-rate: compliance-rate,
        incident-count: incident-count,
        last-audit-date: u0
      }
    )
    (ok true)
  )
)

(define-read-only (get-driver (driver-id uint))
  (map-get? driver-records { driver-id: driver-id })
)

(define-read-only (get-emergency-procedure (procedure-id uint))
  (map-get? emergency-procedures { procedure-id: procedure-id })
)

(define-read-only (get-behavior-incident (behavior-id uint))
  (map-get? behavioral-management { behavior-id: behavior-id })
)

(define-read-only (get-compliance (compliance-id uint))
  (map-get? compliance-tracking { compliance-id: compliance-id })
)

(define-read-only (get-training (training-id uint))
  (map-get? training-records { training-id: training-id })
)

(define-read-only (get-district-status (district-id uint))
  (map-get? district-compliance-status { district-id: district-id })
)

