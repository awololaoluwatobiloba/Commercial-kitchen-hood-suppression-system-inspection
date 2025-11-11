;; Commercial Kitchen Hood Suppression System Inspection Contract
;; Manages inspection scheduling, hood cleaning coordination, and fire safety compliance

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-status (err u104))
(define-constant err-inspection-overdue (err u105))
(define-constant err-invalid-date (err u106))

;; Data Variables
(define-data-var inspection-id-nonce uint u0)
(define-data-var cleaning-id-nonce uint u0)
(define-data-var test-id-nonce uint u0)
(define-data-var compliance-id-nonce uint u0)

;; Data Maps
(define-map kitchens
    { kitchen-id: uint }
    {
        owner: principal,
        location: (string-ascii 100),
        registered-at: uint,
        active: bool,
        last-inspection: uint,
        compliance-status: (string-ascii 20)
    }
)

(define-map inspections
    { inspection-id: uint }
    {
        kitchen-id: uint,
        inspector: principal,
        scheduled-date: uint,
        completed-date: uint,
        status: (string-ascii 20),
        findings: (string-ascii 500),
        passed: bool,
        next-due-date: uint
    }
)

(define-map hood-cleanings
    { cleaning-id: uint }
    {
        kitchen-id: uint,
        service-provider: principal,
        scheduled-date: uint,
        completed-date: uint,
        status: (string-ascii 20),
        grease-buildup-level: uint,
        cleaning-verified: bool
    }
)

(define-map suppression-tests
    { test-id: uint }
    {
        kitchen-id: uint,
        inspector: principal,
        test-date: uint,
        system-type: (string-ascii 50),
        pressure-test-passed: bool,
        nozzle-test-passed: bool,
        manual-activation-passed: bool,
        automatic-activation-passed: bool,
        overall-result: bool
    }
)

(define-map compliance-records
    { compliance-id: uint }
    {
        kitchen-id: uint,
        record-date: uint,
        inspection-id: uint,
        cleaning-id: uint,
        test-id: uint,
        compliant: bool,
        certificate-issued: bool,
        expires-at: uint
    }
)

(define-map authorized-inspectors principal bool)
(define-map authorized-cleaners principal bool)

;; Private Functions
(define-private (is-owner)
    (is-eq tx-sender contract-owner)
)

(define-private (is-authorized-inspector)
    (default-to false (map-get? authorized-inspectors tx-sender))
)

(define-private (is-authorized-cleaner)
    (default-to false (map-get? authorized-cleaners tx-sender))
)

(define-private (calculate-next-inspection (current-date uint))
    (+ current-date u15768000) ;; 6 months in seconds (approximate)
)

;; Public Functions - Kitchen Management
(define-public (register-kitchen (location (string-ascii 100)))
    (let
        (
            (kitchen-id (+ (var-get inspection-id-nonce) u1))
        )
        (asserts! (is-none (map-get? kitchens { kitchen-id: kitchen-id })) err-already-exists)
        (map-set kitchens
            { kitchen-id: kitchen-id }
            {
                owner: tx-sender,
                location: location,
                registered-at: block-height,
                active: true,
                last-inspection: u0,
                compliance-status: "pending"
            }
        )
        (var-set inspection-id-nonce kitchen-id)
        (ok kitchen-id)
    )
)

(define-public (update-kitchen-status (kitchen-id uint) (active bool))
    (let
        (
            (kitchen (unwrap! (map-get? kitchens { kitchen-id: kitchen-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get owner kitchen)) err-unauthorized)
        (map-set kitchens
            { kitchen-id: kitchen-id }
            (merge kitchen { active: active })
        )
        (ok true)
    )
)

;; Public Functions - Inspector Management
(define-public (authorize-inspector (inspector principal))
    (begin
        (asserts! (is-owner) err-owner-only)
        (ok (map-set authorized-inspectors inspector true))
    )
)

(define-public (revoke-inspector (inspector principal))
    (begin
        (asserts! (is-owner) err-owner-only)
        (ok (map-delete authorized-inspectors inspector))
    )
)

(define-public (authorize-cleaner (cleaner principal))
    (begin
        (asserts! (is-owner) err-owner-only)
        (ok (map-set authorized-cleaners cleaner true))
    )
)

(define-public (revoke-cleaner (cleaner principal))
    (begin
        (asserts! (is-owner) err-owner-only)
        (ok (map-delete authorized-cleaners cleaner))
    )
)

;; Public Functions - Inspection Management
(define-public (schedule-inspection (kitchen-id uint) (scheduled-date uint))
    (let
        (
            (inspection-id (+ (var-get inspection-id-nonce) u1))
            (kitchen (unwrap! (map-get? kitchens { kitchen-id: kitchen-id }) err-not-found))
        )
        (asserts! (is-authorized-inspector) err-unauthorized)
        (asserts! (get active kitchen) err-invalid-status)
        (map-set inspections
            { inspection-id: inspection-id }
            {
                kitchen-id: kitchen-id,
                inspector: tx-sender,
                scheduled-date: scheduled-date,
                completed-date: u0,
                status: "scheduled",
                findings: "",
                passed: false,
                next-due-date: (calculate-next-inspection scheduled-date)
            }
        )
        (var-set inspection-id-nonce inspection-id)
        (ok inspection-id)
    )
)

(define-public (complete-inspection 
    (inspection-id uint) 
    (findings (string-ascii 500)) 
    (passed bool))
    (let
        (
            (inspection (unwrap! (map-get? inspections { inspection-id: inspection-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get inspector inspection)) err-unauthorized)
        (asserts! (is-eq (get status inspection) "scheduled") err-invalid-status)
        (map-set inspections
            { inspection-id: inspection-id }
            (merge inspection {
                completed-date: block-height,
                status: "completed",
                findings: findings,
                passed: passed
            })
        )
        (let
            (
                (kitchen (unwrap! (map-get? kitchens { kitchen-id: (get kitchen-id inspection) }) err-not-found))
            )
            (map-set kitchens
                { kitchen-id: (get kitchen-id inspection) }
                (merge kitchen {
                    last-inspection: block-height,
                    compliance-status: (if passed "compliant" "non-compliant")
                })
            )
        )
        (ok true)
    )
)

;; Public Functions - Hood Cleaning Management
(define-public (schedule-cleaning (kitchen-id uint) (scheduled-date uint))
    (let
        (
            (cleaning-id (+ (var-get cleaning-id-nonce) u1))
            (kitchen (unwrap! (map-get? kitchens { kitchen-id: kitchen-id }) err-not-found))
        )
        (asserts! (is-authorized-cleaner) err-unauthorized)
        (asserts! (get active kitchen) err-invalid-status)
        (map-set hood-cleanings
            { cleaning-id: cleaning-id }
            {
                kitchen-id: kitchen-id,
                service-provider: tx-sender,
                scheduled-date: scheduled-date,
                completed-date: u0,
                status: "scheduled",
                grease-buildup-level: u0,
                cleaning-verified: false
            }
        )
        (var-set cleaning-id-nonce cleaning-id)
        (ok cleaning-id)
    )
)

(define-public (complete-cleaning 
    (cleaning-id uint) 
    (grease-level uint))
    (let
        (
            (cleaning (unwrap! (map-get? hood-cleanings { cleaning-id: cleaning-id }) err-not-found))
        )
        (asserts! (is-eq tx-sender (get service-provider cleaning)) err-unauthorized)
        (asserts! (is-eq (get status cleaning) "scheduled") err-invalid-status)
        (map-set hood-cleanings
            { cleaning-id: cleaning-id }
            (merge cleaning {
                completed-date: block-height,
                status: "completed",
                grease-buildup-level: grease-level,
                cleaning-verified: true
            })
        )
        (ok true)
    )
)

;; Public Functions - Suppression System Testing
(define-public (conduct-suppression-test
    (kitchen-id uint)
    (system-type (string-ascii 50))
    (pressure-passed bool)
    (nozzle-passed bool)
    (manual-passed bool)
    (automatic-passed bool))
    (let
        (
            (test-id (+ (var-get test-id-nonce) u1))
            (kitchen (unwrap! (map-get? kitchens { kitchen-id: kitchen-id }) err-not-found))
            (overall (and (and pressure-passed nozzle-passed) (and manual-passed automatic-passed)))
        )
        (asserts! (is-authorized-inspector) err-unauthorized)
        (asserts! (get active kitchen) err-invalid-status)
        (map-set suppression-tests
            { test-id: test-id }
            {
                kitchen-id: kitchen-id,
                inspector: tx-sender,
                test-date: block-height,
                system-type: system-type,
                pressure-test-passed: pressure-passed,
                nozzle-test-passed: nozzle-passed,
                manual-activation-passed: manual-passed,
                automatic-activation-passed: automatic-passed,
                overall-result: overall
            }
        )
        (var-set test-id-nonce test-id)
        (ok test-id)
    )
)

;; Public Functions - Compliance Documentation
(define-public (issue-compliance-certificate
    (kitchen-id uint)
    (inspection-id uint)
    (cleaning-id uint)
    (test-id uint))
    (let
        (
            (compliance-id (+ (var-get compliance-id-nonce) u1))
            (kitchen (unwrap! (map-get? kitchens { kitchen-id: kitchen-id }) err-not-found))
            (inspection (unwrap! (map-get? inspections { inspection-id: inspection-id }) err-not-found))
            (test (unwrap! (map-get? suppression-tests { test-id: test-id }) err-not-found))
            (compliant (and (get passed inspection) (get overall-result test)))
        )
        (asserts! (is-authorized-inspector) err-unauthorized)
        (map-set compliance-records
            { compliance-id: compliance-id }
            {
                kitchen-id: kitchen-id,
                record-date: block-height,
                inspection-id: inspection-id,
                cleaning-id: cleaning-id,
                test-id: test-id,
                compliant: compliant,
                certificate-issued: true,
                expires-at: (calculate-next-inspection block-height)
            }
        )
        (var-set compliance-id-nonce compliance-id)
        (ok compliance-id)
    )
)

;; Read-Only Functions
(define-read-only (get-kitchen (kitchen-id uint))
    (ok (map-get? kitchens { kitchen-id: kitchen-id }))
)

(define-read-only (get-inspection (inspection-id uint))
    (ok (map-get? inspections { inspection-id: inspection-id }))
)

(define-read-only (get-cleaning (cleaning-id uint))
    (ok (map-get? hood-cleanings { cleaning-id: cleaning-id }))
)

(define-read-only (get-suppression-test (test-id uint))
    (ok (map-get? suppression-tests { test-id: test-id }))
)

(define-read-only (get-compliance-record (compliance-id uint))
    (ok (map-get? compliance-records { compliance-id: compliance-id }))
)

(define-read-only (is-inspector-authorized (inspector principal))
    (ok (default-to false (map-get? authorized-inspectors inspector)))
)

(define-read-only (is-cleaner-authorized (cleaner principal))
    (ok (default-to false (map-get? authorized-cleaners cleaner)))
)

