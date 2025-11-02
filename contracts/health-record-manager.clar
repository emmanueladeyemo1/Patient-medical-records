;; Patient Medical Records Management Contract
;; Patient-controlled health record system with provider access management

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-access-expired (err u104))
(define-constant err-not-patient (err u105))
(define-constant err-invalid-permission (err u106))
(define-constant err-emergency-only (err u107))

;; Data Variables
(define-data-var record-counter uint u0)
(define-data-var access-log-counter uint u0)

;; Data Maps
(define-map medical-records
  { record-id: uint }
  {
    patient: principal,
    record-hash: (buff 32),
    record-type: (string-ascii 50),
    created-at: uint,
    updated-at: uint,
    version: uint,
    encrypted: bool,
    metadata: (string-utf8 256)
  }
)

(define-map patient-records
  { patient: principal }
  {
    total-records: uint,
    registered-at: uint,
    emergency-contact: (optional principal)
  }
)

(define-map access-permissions
  { record-id: uint, provider: principal }
  {
    granted-by: principal,
    granted-at: uint,
    expires-at: uint,
    access-level: (string-ascii 20),
    active: bool
  }
)

(define-map healthcare-providers
  { provider: principal }
  {
    registered: bool,
    specialty: (string-ascii 100),
    registered-at: uint,
    total-accesses: uint
  }
)

(define-map access-audit-log
  { log-id: uint }
  {
    record-id: uint,
    accessor: principal,
    access-type: (string-ascii 20),
    accessed-at: uint,
    authorized: bool
  }
)

(define-map emergency-access
  { provider: principal, patient: principal }
  {
    activated-at: uint,
    reason: (string-utf8 256),
    expires-at: uint
  }
)

(define-map record-sharing-history
  { record-id: uint, provider: principal }
  {
    share-count: uint,
    last-accessed: uint,
    access-duration: uint
  }
)

;; Read-only functions
(define-read-only (get-record-info (record-id uint))
  (ok (map-get? medical-records { record-id: record-id }))
)

(define-read-only (get-patient-info (patient principal))
  (ok (map-get? patient-records { patient: patient }))
)

(define-read-only (get-access-permission (record-id uint) (provider principal))
  (ok (map-get? access-permissions { record-id: record-id, provider: provider }))
)

(define-read-only (is-provider-registered (provider principal))
  (match (map-get? healthcare-providers { provider: provider })
    entry (ok (get registered entry))
    (ok false)
  )
)

(define-read-only (has-active-access (record-id uint) (provider principal))
  (match (map-get? access-permissions { record-id: record-id, provider: provider })
    permission
      (ok (and 
        (get active permission)
        (< block-height (get expires-at permission))
      ))
    (ok false)
  )
)

(define-read-only (get-audit-log (log-id uint))
  (ok (map-get? access-audit-log { log-id: log-id }))
)

(define-read-only (get-record-counter)
  (ok (var-get record-counter))
)

;; Patient registration
(define-public (register-patient (emergency-contact (optional principal)))
  (let
    (
      (existing (map-get? patient-records { patient: tx-sender }))
    )
    (asserts! (is-none existing) err-already-exists)
    
    (map-set patient-records
      { patient: tx-sender }
      {
        total-records: u0,
        registered-at: block-height,
        emergency-contact: emergency-contact
      }
    )
    
    (ok true)
  )
)

;; Provider registration
(define-public (register-provider (specialty (string-ascii 100)))
  (let
    (
      (existing (map-get? healthcare-providers { provider: tx-sender }))
    )
    (asserts! (is-none existing) err-already-exists)
    
    (map-set healthcare-providers
      { provider: tx-sender }
      {
        registered: true,
        specialty: specialty,
        registered-at: block-height,
        total-accesses: u0
      }
    )
    
    (ok true)
  )
)

;; Record management
(define-public (create-record
  (record-hash (buff 32))
  (record-type (string-ascii 50))
  (encrypted bool)
  (metadata (string-utf8 256))
)
  (let
    (
      (record-id (+ (var-get record-counter) u1))
      (patient-info (unwrap! (map-get? patient-records { patient: tx-sender }) err-not-patient))
    )
    
    (map-set medical-records
      { record-id: record-id }
      {
        patient: tx-sender,
        record-hash: record-hash,
        record-type: record-type,
        created-at: block-height,
        updated-at: block-height,
        version: u1,
        encrypted: encrypted,
        metadata: metadata
      }
    )
    
    (map-set patient-records
      { patient: tx-sender }
      (merge patient-info { total-records: (+ (get total-records patient-info) u1) })
    )
    
    (var-set record-counter record-id)
    (ok record-id)
  )
)

(define-public (update-record
  (record-id uint)
  (new-hash (buff 32))
  (metadata (string-utf8 256))
)
  (let
    (
      (record (unwrap! (map-get? medical-records { record-id: record-id }) err-not-found))
    )
    (asserts! (is-eq (get patient record) tx-sender) err-unauthorized)
    
    (map-set medical-records
      { record-id: record-id }
      (merge record {
        record-hash: new-hash,
        updated-at: block-height,
        version: (+ (get version record) u1),
        metadata: metadata
      })
    )
    
    (ok true)
  )
)

;; Access permission management
(define-public (grant-access
  (record-id uint)
  (provider principal)
  (expires-at uint)
  (access-level (string-ascii 20))
)
  (let
    (
      (record (unwrap! (map-get? medical-records { record-id: record-id }) err-not-found))
      (provider-info (unwrap! (map-get? healthcare-providers { provider: provider }) err-not-found))
    )
    (asserts! (is-eq (get patient record) tx-sender) err-unauthorized)
    (asserts! (get registered provider-info) err-not-found)
    (asserts! (> expires-at block-height) err-invalid-permission)
    
    (map-set access-permissions
      { record-id: record-id, provider: provider }
      {
        granted-by: tx-sender,
        granted-at: block-height,
        expires-at: expires-at,
        access-level: access-level,
        active: true
      }
    )
    
    ;; Initialize sharing history
    (map-set record-sharing-history
      { record-id: record-id, provider: provider }
      {
        share-count: u0,
        last-accessed: u0,
        access-duration: (- expires-at block-height)
      }
    )
    
    (ok true)
  )
)

(define-public (revoke-access (record-id uint) (provider principal))
  (let
    (
      (record (unwrap! (map-get? medical-records { record-id: record-id }) err-not-found))
      (permission (unwrap! (map-get? access-permissions { record-id: record-id, provider: provider }) err-not-found))
    )
    (asserts! (is-eq (get patient record) tx-sender) err-unauthorized)
    
    (map-set access-permissions
      { record-id: record-id, provider: provider }
      (merge permission { active: false })
    )
    
    (ok true)
  )
)

;; Provider access
(define-public (access-record (record-id uint))
  (let
    (
      (record (unwrap! (map-get? medical-records { record-id: record-id }) err-not-found))
      (permission (unwrap! (map-get? access-permissions { record-id: record-id, provider: tx-sender }) err-unauthorized))
      (provider-info (unwrap! (map-get? healthcare-providers { provider: tx-sender }) err-not-found))
      (log-id (+ (var-get access-log-counter) u1))
      (sharing-history (default-to
        { share-count: u0, last-accessed: u0, access-duration: u0 }
        (map-get? record-sharing-history { record-id: record-id, provider: tx-sender })
      ))
    )
    (asserts! (get active permission) err-unauthorized)
    (asserts! (< block-height (get expires-at permission)) err-access-expired)
    
    ;; Log access
    (map-set access-audit-log
      { log-id: log-id }
      {
        record-id: record-id,
        accessor: tx-sender,
        access-type: "provider-access",
        accessed-at: block-height,
        authorized: true
      }
    )
    
    ;; Update sharing history
    (map-set record-sharing-history
      { record-id: record-id, provider: tx-sender }
      (merge sharing-history {
        share-count: (+ (get share-count sharing-history) u1),
        last-accessed: block-height
      })
    )
    
    ;; Update provider stats
    (map-set healthcare-providers
      { provider: tx-sender }
      (merge provider-info { total-accesses: (+ (get total-accesses provider-info) u1) })
    )
    
    (var-set access-log-counter log-id)
    (ok record)
  )
)

;; Emergency access
(define-public (activate-emergency-access
  (patient principal)
  (reason (string-utf8 256))
  (duration uint)
)
  (let
    (
      (provider-info (unwrap! (map-get? healthcare-providers { provider: tx-sender }) err-not-found))
      (expires-at (+ block-height duration))
    )
    (asserts! (get registered provider-info) err-not-found)
    
    (map-set emergency-access
      { provider: tx-sender, patient: patient }
      {
        activated-at: block-height,
        reason: reason,
        expires-at: expires-at
      }
    )
    
    (ok true)
  )
)

(define-public (access-emergency-record (record-id uint))
  (let
    (
      (record (unwrap! (map-get? medical-records { record-id: record-id }) err-not-found))
      (emergency (unwrap! (map-get? emergency-access { provider: tx-sender, patient: (get patient record) }) err-emergency-only))
      (log-id (+ (var-get access-log-counter) u1))
    )
    (asserts! (< block-height (get expires-at emergency)) err-access-expired)
    
    ;; Log emergency access
    (map-set access-audit-log
      { log-id: log-id }
      {
        record-id: record-id,
        accessor: tx-sender,
        access-type: "emergency-access",
        accessed-at: block-height,
        authorized: true
      }
    )
    
    (var-set access-log-counter log-id)
    (ok record)
  )
)

;; Initialize
(begin
  (var-set record-counter u0)
  (var-set access-log-counter u0)
)


;; title: health-record-manager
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

