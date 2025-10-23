(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-registered (err u101))
(define-constant err-already-registered (err u102))
(define-constant err-insufficient-funds (err u103))
(define-constant err-scholarship-not-found (err u104))
(define-constant err-application-not-found (err u105))
(define-constant err-invalid-amount (err u106))
(define-constant err-unauthorized (err u107))
(define-constant err-already-applied (err u108))
(define-constant err-application-closed (err u109))
(define-constant err-already-awarded (err u110))
(define-constant err-invalid-gpa (err u111))
(define-constant err-milestone-not-found (err u112))

(define-data-var next-user-id uint u1)
(define-data-var next-scholarship-id uint u1)
(define-data-var next-application-id uint u1)
(define-data-var next-milestone-id uint u1)
(define-data-var total-users uint u0)
(define-data-var total-scholarships uint u0)
(define-data-var total-funds-distributed uint u0)
(define-data-var registration-fee uint u15000)
(define-data-var platform-fee-rate uint u25)

(define-map scholarship-users principal {
    id: uint,
    name: (string-ascii 256),
    user-type: (string-ascii 32),
    institution: (string-ascii 256),
    academic-level: (string-ascii 64),
    field-of-study: (string-ascii 128),
    gpa: uint,
    verification-status: bool,
    reputation: uint,
    join-block: uint,
    active: bool,
    scholarships-received: uint,
    total-funding-received: uint
})

(define-map scholarship-programs uint {
    id: uint,
    title: (string-ascii 256),
    description: (string-ascii 512),
    sponsor: principal,
    funding-amount: uint,
    available-slots: uint,
    filled-slots: uint,
    academic-level: (string-ascii 64),
    field-requirement: (string-ascii 128),
    min-gpa-requirement: uint,
    application-deadline: uint,
    created-block: uint,
    active: bool,
    renewable: bool,
    disbursement-schedule: (string-ascii 128)
})

(define-map scholarship-applications uint {
    id: uint,
    scholarship-id: uint,
    applicant: principal,
    essay: (string-ascii 1024),
    gpa: uint,
    academic-achievements: (string-ascii 512),
    extracurricular: (string-ascii 512),
    financial-need-score: uint,
    application-block: uint,
    status: (string-ascii 32),
    review-score: uint,
    reviewed-by: (optional principal),
    awarded: bool
})

(define-map scholarship-awards uint {
    scholarship-id: uint,
    recipient: principal,
    award-amount: uint,
    award-block: uint,
    disbursement-status: (string-ascii 32),
    disbursed-amount: uint,
    academic-requirements-met: bool,
    completion-percentage: uint
})

(define-map academic-milestones uint {
    id: uint,
    student: principal,
    scholarship-id: uint,
    milestone-type: (string-ascii 64),
    description: (string-ascii 512),
    achievement-date: uint,
    gpa-update: uint,
    credits-completed: uint,
    verified: bool,
    verifier: (optional principal)
})

(define-map scholarship-funds uint {
    scholarship-id: uint,
    sponsor: principal,
    total-funded: uint,
    available-balance: uint,
    reserved-amount: uint,
    disbursed-amount: uint,
    last-funding-block: uint
})

(define-map review-panel {scholarship-id: uint, reviewer: principal} {
    assigned-block: uint,
    reviews-completed: uint,
    average-score-given: uint,
    active: bool
})

(define-data-var next-award-id uint u1)

(define-public (register-user 
    (name (string-ascii 256))
    (user-type (string-ascii 32))
    (institution (string-ascii 256))
    (academic-level (string-ascii 64))
    (field-of-study (string-ascii 128))
    (gpa uint)
)
    (let ((user-id (var-get next-user-id)))
        (asserts! (is-none (map-get? scholarship-users tx-sender)) err-already-registered)
        (asserts! (<= gpa u400) err-invalid-gpa)
        (try! (stx-transfer? (var-get registration-fee) tx-sender (as-contract tx-sender)))
        (map-set scholarship-users tx-sender {
            id: user-id,
            name: name,
            user-type: user-type,
            institution: institution,
            academic-level: academic-level,
            field-of-study: field-of-study,
            gpa: gpa,
            verification-status: false,
            reputation: u100,
            join-block: stacks-block-height,
            active: true,
            scholarships-received: u0,
            total-funding-received: u0
        })
        (var-set next-user-id (+ user-id u1))
        (var-set total-users (+ (var-get total-users) u1))
        (ok user-id)
    )
)

(define-public (create-scholarship-program 
    (title (string-ascii 256))
    (description (string-ascii 512))
    (funding-amount uint)
    (available-slots uint)
    (academic-level (string-ascii 64))
    (field-requirement (string-ascii 128))
    (min-gpa-requirement uint)
    (application-deadline-blocks uint)
    (renewable bool)
    (disbursement-schedule (string-ascii 128))
)
    (let ((scholarship-id (var-get next-scholarship-id)))
        (asserts! (is-some (map-get? scholarship-users tx-sender)) err-not-registered)
        (asserts! (> funding-amount u0) err-invalid-amount)
        (asserts! (> available-slots u0) err-invalid-amount)
        (asserts! (<= min-gpa-requirement u400) err-invalid-gpa)
        (map-set scholarship-programs scholarship-id {
            id: scholarship-id,
            title: title,
            description: description,
            sponsor: tx-sender,
            funding-amount: funding-amount,
            available-slots: available-slots,
            filled-slots: u0,
            academic-level: academic-level,
            field-requirement: field-requirement,
            min-gpa-requirement: min-gpa-requirement,
            application-deadline: (+ stacks-block-height application-deadline-blocks),
            created-block: stacks-block-height,
            active: true,
            renewable: renewable,
            disbursement-schedule: disbursement-schedule
        })
        (map-set scholarship-funds scholarship-id {
            scholarship-id: scholarship-id,
            sponsor: tx-sender,
            total-funded: u0,
            available-balance: u0,
            reserved-amount: u0,
            disbursed-amount: u0,
            last-funding-block: u0
        })
        (var-set next-scholarship-id (+ scholarship-id u1))
        (var-set total-scholarships (+ (var-get total-scholarships) u1))
        (ok scholarship-id)
    )
)

(define-public (fund-scholarship (scholarship-id uint) (amount uint))
    (let ((scholarship (unwrap! (map-get? scholarship-programs scholarship-id) err-scholarship-not-found))
          (fund-record (unwrap! (map-get? scholarship-funds scholarship-id) err-scholarship-not-found)))
        (asserts! (is-eq tx-sender (get sponsor scholarship)) err-unauthorized)
        (asserts! (> amount u0) err-invalid-amount)
        (try! (stx-transfer? amount tx-sender (as-contract tx-sender)))
        (map-set scholarship-funds scholarship-id (merge fund-record {
            total-funded: (+ (get total-funded fund-record) amount),
            available-balance: (+ (get available-balance fund-record) amount),
            last-funding-block: stacks-block-height
        }))
        (ok amount)
    )
)

(define-public (submit-scholarship-application 
    (scholarship-id uint)
    (essay (string-ascii 1024))
    (academic-achievements (string-ascii 512))
    (extracurricular (string-ascii 512))
    (financial-need-score uint)
)
    (let ((scholarship (unwrap! (map-get? scholarship-programs scholarship-id) err-scholarship-not-found))
          (user (unwrap! (map-get? scholarship-users tx-sender) err-not-registered))
          (application-id (var-get next-application-id)))
        (asserts! (< stacks-block-height (get application-deadline scholarship)) err-application-closed)
        (asserts! (>= (get gpa user) (get min-gpa-requirement scholarship)) err-invalid-gpa)
        (asserts! (< (get filled-slots scholarship) (get available-slots scholarship)) err-application-closed)
        (asserts! (<= financial-need-score u100) err-invalid-amount)
        (map-set scholarship-applications application-id {
            id: application-id,
            scholarship-id: scholarship-id,
            applicant: tx-sender,
            essay: essay,
            gpa: (get gpa user),
            academic-achievements: academic-achievements,
            extracurricular: extracurricular,
            financial-need-score: financial-need-score,
            application-block: stacks-block-height,
            status: "submitted",
            review-score: u0,
            reviewed-by: none,
            awarded: false
        })
        (var-set next-application-id (+ application-id u1))
        (ok application-id)
    )
)

(define-public (review-scholarship-application 
    (application-id uint) 
    (review-score uint)
)
    (let ((application (unwrap! (map-get? scholarship-applications application-id) err-application-not-found))
          (reviewer (unwrap! (map-get? scholarship-users tx-sender) err-not-registered)))
        (asserts! (is-eq (get user-type reviewer) "reviewer") err-unauthorized)
        (asserts! (<= review-score u100) err-invalid-amount)
        (map-set scholarship-applications application-id (merge application {
            status: "reviewed",
            review-score: review-score,
            reviewed-by: (some tx-sender)
        }))
        (ok review-score)
    )
)

(define-public (award-scholarship (application-id uint))
    (let ((application (unwrap! (map-get? scholarship-applications application-id) err-application-not-found))
          (scholarship (unwrap! (map-get? scholarship-programs (get scholarship-id application)) err-scholarship-not-found))
          (fund-record (unwrap! (map-get? scholarship-funds (get scholarship-id application)) err-scholarship-not-found))
          (award-id (var-get next-award-id)))
        (asserts! (is-eq tx-sender (get sponsor scholarship)) err-unauthorized)
        (asserts! (is-eq (get status application) "reviewed") err-unauthorized)
        (asserts! (not (get awarded application)) err-already-awarded)
        (asserts! (>= (get available-balance fund-record) (get funding-amount scholarship)) err-insufficient-funds)
        (map-set scholarship-applications application-id (merge application {
            awarded: true,
            status: "awarded"
        }))
        (map-set scholarship-awards award-id {
            scholarship-id: (get scholarship-id application),
            recipient: (get applicant application),
            award-amount: (get funding-amount scholarship),
            award-block: stacks-block-height,
            disbursement-status: "pending",
            disbursed-amount: u0,
            academic-requirements-met: false,
            completion-percentage: u0
        })
        (map-set scholarship-funds (get scholarship-id application) (merge fund-record {
            available-balance: (- (get available-balance fund-record) (get funding-amount scholarship)),
            reserved-amount: (+ (get reserved-amount fund-record) (get funding-amount scholarship))
        }))
        (map-set scholarship-programs (get scholarship-id application) (merge scholarship {
            filled-slots: (+ (get filled-slots scholarship) u1)
        }))
        (let ((recipient (unwrap! (map-get? scholarship-users (get applicant application)) err-not-registered)))
            (map-set scholarship-users (get applicant application) (merge recipient {
                scholarships-received: (+ (get scholarships-received recipient) u1),
                total-funding-received: (+ (get total-funding-received recipient) (get funding-amount scholarship)),
                reputation: (+ (get reputation recipient) u25)
            }))
        )
        (var-set next-award-id (+ award-id u1))
        (ok award-id)
    )
)

(define-public (disburse-scholarship-payment (award-id uint) (amount uint))
    (let ((award (unwrap! (map-get? scholarship-awards award-id) err-application-not-found))
          (scholarship (unwrap! (map-get? scholarship-programs (get scholarship-id award)) err-scholarship-not-found))
          (fund-record (unwrap! (map-get? scholarship-funds (get scholarship-id award)) err-scholarship-not-found))
          (platform-fee (* amount (var-get platform-fee-rate)))
          (disbursement-amount (- amount (/ platform-fee u1000))))
        (asserts! (is-eq tx-sender (get sponsor scholarship)) err-unauthorized)
        (asserts! (>= (get reserved-amount fund-record) amount) err-insufficient-funds)
        (asserts! (<= (+ (get disbursed-amount award) amount) (get award-amount award)) err-invalid-amount)
        (try! (as-contract (stx-transfer? disbursement-amount tx-sender (get recipient award))))
        (map-set scholarship-awards award-id (merge award {
            disbursed-amount: (+ (get disbursed-amount award) amount),
            disbursement-status: "active",
            completion-percentage: (/ (* (+ (get disbursed-amount award) amount) u100) (get award-amount award))
        }))
        (map-set scholarship-funds (get scholarship-id award) (merge fund-record {
            reserved-amount: (- (get reserved-amount fund-record) amount),
            disbursed-amount: (+ (get disbursed-amount fund-record) amount)
        }))
        (var-set total-funds-distributed (+ (var-get total-funds-distributed) amount))
        (ok disbursement-amount)
    )
)

(define-public (submit-academic-milestone 
    (scholarship-id uint)
    (milestone-type (string-ascii 64))
    (description (string-ascii 512))
    (gpa-update uint)
    (credits-completed uint)
)
    (let ((milestone-id (var-get next-milestone-id)))
        (asserts! (is-some (map-get? scholarship-users tx-sender)) err-not-registered)
        (asserts! (<= gpa-update u400) err-invalid-gpa)
        (map-set academic-milestones milestone-id {
            id: milestone-id,
            student: tx-sender,
            scholarship-id: scholarship-id,
            milestone-type: milestone-type,
            description: description,
            achievement-date: stacks-block-height,
            gpa-update: gpa-update,
            credits-completed: credits-completed,
            verified: false,
            verifier: none
        })
        (var-set next-milestone-id (+ milestone-id u1))
        (ok milestone-id)
    )
)

(define-public (verify-academic-milestone (milestone-id uint))
    (let ((milestone (unwrap! (map-get? academic-milestones milestone-id) err-milestone-not-found))
          (verifier (unwrap! (map-get? scholarship-users tx-sender) err-not-registered)))
        (asserts! (is-eq (get user-type verifier) "institution") err-unauthorized)
        (map-set academic-milestones milestone-id (merge milestone {
            verified: true,
            verifier: (some tx-sender)
        }))
        (let ((student (unwrap! (map-get? scholarship-users (get student milestone)) err-not-registered)))
            (map-set scholarship-users (get student milestone) (merge student {
                gpa: (get gpa-update milestone),
                reputation: (+ (get reputation student) u10)
            }))
        )
        (ok true)
    )
)

(define-public (update-scholarship-status (scholarship-id uint) (active bool))
    (let ((scholarship (unwrap! (map-get? scholarship-programs scholarship-id) err-scholarship-not-found)))
        (asserts! (is-eq tx-sender (get sponsor scholarship)) err-unauthorized)
        (map-set scholarship-programs scholarship-id (merge scholarship {active: active}))
        (ok active)
    )
)

(define-public (verify-user (user-principal principal))
    (let ((user (unwrap! (map-get? scholarship-users user-principal) err-not-registered)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set scholarship-users user-principal (merge user {
            verification-status: true,
            reputation: (+ (get reputation user) u50)
        }))
        (ok true)
    )
)

(define-public (deactivate-user (user-principal principal))
    (let ((user (unwrap! (map-get? scholarship-users user-principal) err-not-registered)))
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (map-set scholarship-users user-principal (merge user {active: false}))
        (ok true)
    )
)

(define-read-only (get-user (user-principal principal))
    (map-get? scholarship-users user-principal)
)

(define-read-only (get-scholarship-program (scholarship-id uint))
    (map-get? scholarship-programs scholarship-id)
)

(define-read-only (get-scholarship-application (application-id uint))
    (map-get? scholarship-applications application-id)
)

(define-read-only (get-scholarship-award (award-id uint))
    (map-get? scholarship-awards award-id)
)

(define-read-only (get-academic-milestone (milestone-id uint))
    (map-get? academic-milestones milestone-id)
)

(define-read-only (get-scholarship-funds (scholarship-id uint))
    (map-get? scholarship-funds scholarship-id)
)

(define-read-only (get-platform-stats)
    (ok {
        total-users: (var-get total-users),
        total-scholarships: (var-get total-scholarships),
        total-funds-distributed: (var-get total-funds-distributed),
        registration-fee: (var-get registration-fee),
        platform-fee-rate: (var-get platform-fee-rate),
        total-applications: (- (var-get next-application-id) u1),
        total-awards: (- (var-get next-award-id) u1),
        total-milestones: (- (var-get next-milestone-id) u1)
    })
)

(define-read-only (check-scholarship-eligibility (user-principal principal) (scholarship-id uint))
    (match (map-get? scholarship-users user-principal)
        user (match (map-get? scholarship-programs scholarship-id)
            scholarship 
                (if (and 
                    (>= (get gpa user) (get min-gpa-requirement scholarship))
                    (< stacks-block-height (get application-deadline scholarship))
                    (< (get filled-slots scholarship) (get available-slots scholarship))
                    (get active scholarship)
                )
                    (ok true)
                    (ok false)
                )
            err-scholarship-not-found
        )
        err-not-registered
    )
)

(define-read-only (get-user-scholarships (user-principal principal))
    (ok user-principal)
)