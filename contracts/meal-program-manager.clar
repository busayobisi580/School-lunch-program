;; meal-program-manager
;; Nutrition assistance platform managing student meal eligibility,
;; menu planning, dietary restrictions, and reimbursement tracking

;; Constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-STUDENT-NOT-FOUND (err u101))
(define-constant ERR-MENU-NOT-FOUND (err u102))
(define-constant ERR-MEAL-NOT-FOUND (err u103))
(define-constant ERR-INVALID-ELIGIBILITY (err u104))
(define-constant ERR-EXPIRED-ELIGIBILITY (err u105))
(define-constant ERR-INVALID-NUTRITION (err u106))
(define-constant ERR-REIMBURSEMENT-EXISTS (err u107))
(define-constant ERR-INVALID-AMOUNT (err u108))
(define-constant ERR-ALREADY-EXISTS (err u109))
(define-constant ERR-INVALID-DATE (err u110))

;; Eligibility status constants
(define-constant STATUS-FREE "free")
(define-constant STATUS-REDUCED "reduced")
(define-constant STATUS-PAID "paid")
(define-constant STATUS-DENIED "denied")

;; Meal type constants
(define-constant MEAL-BREAKFAST "breakfast")
(define-constant MEAL-LUNCH "lunch")
(define-constant MEAL-SNACK "snack")

;; Reimbursement rates (in cents)
(define-constant RATE-FREE-BREAKFAST u205)
(define-constant RATE-FREE-LUNCH u410)
(define-constant RATE-REDUCED-BREAKFAST u175)
(define-constant RATE-REDUCED-LUNCH u370)
(define-constant RATE-PAID-BREAKFAST u35)
(define-constant RATE-PAID-LUNCH u40)

;; Nutrition standards
(define-constant MIN-CALORIES u500)
(define-constant MAX-CALORIES u900)
(define-constant MAX-SODIUM u1200)

;; Data Variables
(define-data-var student-id-counter uint u0)
(define-data-var menu-id-counter uint u0)
(define-data-var meal-id-counter uint u0)
(define-data-var reimbursement-id-counter uint u0)
(define-data-var dietary-restriction-id-counter uint u0)

;; Data Maps

;; Students map - stores student eligibility and information
(define-map students
  uint
  {
    eligibility-status: (string-ascii 20),
    approved-by: principal,
    approval-date: uint,
    expiration-date: uint,
    household-size: uint,
    is-active: bool,
    total-meals-received: uint
  }
)

;; Dietary restrictions map - tracks allergies and accommodations
(define-map dietary-restrictions
  uint
  {
    student-id: uint,
    restriction-type: (string-ascii 50),
    severity: (string-ascii 20),
    notes: (string-ascii 200),
    added-date: uint,
    verified-by: principal
  }
)

;; Menus map - stores meal plans and nutritional content
(define-map menus
  uint
  {
    week-number: uint,
    meal-type: (string-ascii 20),
    day-of-week: uint,
    entree: (string-ascii 100),
    calories: uint,
    sodium: uint,
    protein: uint,
    meets-standards: bool,
    created-by: principal,
    created-date: uint
  }
)

;; Meals served map - records daily meal service
(define-map meals-served
  uint
  {
    student-id: uint,
    menu-id: uint,
    meal-date: uint,
    meal-type: (string-ascii 20),
    eligibility-at-service: (string-ascii 20),
    accommodations-provided: bool,
    recorded-by: principal
  }
)

;; Reimbursements map - manages funding calculations
(define-map reimbursements
  uint
  {
    month: uint,
    year: uint,
    free-breakfast-count: uint,
    free-lunch-count: uint,
    reduced-breakfast-count: uint,
    reduced-lunch-count: uint,
    paid-breakfast-count: uint,
    paid-lunch-count: uint,
    total-amount: uint,
    submitted-by: principal,
    submitted-date: uint,
    is-processed: bool
  }
)

;; Student dietary restrictions lookup
(define-map student-restrictions
  {student-id: uint, restriction-id: uint}
  bool
)

;; Program administrators map
(define-map program-administrators principal bool)

;; Nutrition staff map
(define-map nutrition-staff principal bool)

;; Read-only functions

;; Get student details
(define-read-only (get-student (student-id uint))
  (map-get? students student-id)
)

;; Get dietary restriction
(define-read-only (get-dietary-restriction (restriction-id uint))
  (map-get? dietary-restrictions restriction-id)
)

;; Get menu details
(define-read-only (get-menu (menu-id uint))
  (map-get? menus menu-id)
)

;; Get meal record
(define-read-only (get-meal-record (meal-id uint))
  (map-get? meals-served meal-id)
)

;; Get reimbursement
(define-read-only (get-reimbursement (reimbursement-id uint))
  (map-get? reimbursements reimbursement-id)
)

;; Get counters
(define-read-only (get-student-counter)
  (var-get student-id-counter)
)

(define-read-only (get-menu-counter)
  (var-get menu-id-counter)
)

(define-read-only (get-meal-counter)
  (var-get meal-id-counter)
)

(define-read-only (get-reimbursement-counter)
  (var-get reimbursement-id-counter)
)

(define-read-only (get-dietary-restriction-counter)
  (var-get dietary-restriction-id-counter)
)

;; Check if principal is administrator
(define-read-only (is-administrator (admin principal))
  (default-to false (map-get? program-administrators admin))
)

;; Check if principal is nutrition staff
(define-read-only (is-nutrition-staff (staff principal))
  (default-to false (map-get? nutrition-staff staff))
)

;; Check if student has dietary restriction
(define-read-only (has-dietary-restriction (student-id uint) (restriction-id uint))
  (default-to false (map-get? student-restrictions {student-id: student-id, restriction-id: restriction-id}))
)

;; Private functions

;; Validate eligibility status
(define-private (is-valid-eligibility (status (string-ascii 20)))
  (or
    (is-eq status STATUS-FREE)
    (is-eq status STATUS-REDUCED)
    (is-eq status STATUS-PAID)
  )
)

;; Validate meal type
(define-private (is-valid-meal-type (meal-type (string-ascii 20)))
  (or
    (is-eq meal-type MEAL-BREAKFAST)
    (is-eq meal-type MEAL-LUNCH)
    (is-eq meal-type MEAL-SNACK)
  )
)

;; Check if nutrition meets standards
(define-private (meets-nutrition-standards (calories uint) (sodium uint))
  (and
    (>= calories MIN-CALORIES)
    (<= calories MAX-CALORIES)
    (<= sodium MAX-SODIUM)
  )
)

;; Calculate reimbursement amount
(define-private (calculate-reimbursement-total
    (free-breakfast uint)
    (free-lunch uint)
    (reduced-breakfast uint)
    (reduced-lunch uint)
    (paid-breakfast uint)
    (paid-lunch uint)
  )
  (+
    (* free-breakfast RATE-FREE-BREAKFAST)
    (* free-lunch RATE-FREE-LUNCH)
    (* reduced-breakfast RATE-REDUCED-BREAKFAST)
    (* reduced-lunch RATE-REDUCED-LUNCH)
    (* paid-breakfast RATE-PAID-BREAKFAST)
    (* paid-lunch RATE-PAID-LUNCH)
  )
)

;; Public functions

;; Initialize contract owner as administrator
(begin
  (map-set program-administrators CONTRACT-OWNER true)
  (map-set nutrition-staff CONTRACT-OWNER true)
)

;; Register student eligibility
(define-public (register-student
    (eligibility-status (string-ascii 20))
    (expiration-date uint)
    (household-size uint)
  )
  (let
    (
      (new-student-id (+ (var-get student-id-counter) u1))
      (caller tx-sender)
    )
    ;; Validate caller is administrator
    (asserts! (is-administrator caller) ERR-NOT-AUTHORIZED)
    ;; Validate eligibility status
    (asserts! (is-valid-eligibility eligibility-status) ERR-INVALID-ELIGIBILITY)
    ;; Validate expiration date
    (asserts! (> expiration-date block-height) ERR-INVALID-DATE)
    
    ;; Store student information
    (map-set students new-student-id
      {
        eligibility-status: eligibility-status,
        approved-by: caller,
        approval-date: block-height,
        expiration-date: expiration-date,
        household-size: household-size,
        is-active: true,
        total-meals-received: u0
      }
    )
    
    ;; Increment counter
    (var-set student-id-counter new-student-id)
    (ok new-student-id)
  )
)

;; Update student eligibility
(define-public (update-student-eligibility
    (student-id uint)
    (eligibility-status (string-ascii 20))
    (expiration-date uint)
  )
  (let
    (
      (student (unwrap! (map-get? students student-id) ERR-STUDENT-NOT-FOUND))
      (caller tx-sender)
    )
    ;; Validate caller is administrator
    (asserts! (is-administrator caller) ERR-NOT-AUTHORIZED)
    ;; Validate eligibility status
    (asserts! (is-valid-eligibility eligibility-status) ERR-INVALID-ELIGIBILITY)
    ;; Validate expiration date
    (asserts! (> expiration-date block-height) ERR-INVALID-DATE)
    
    ;; Update student eligibility
    (map-set students student-id
      (merge student {
        eligibility-status: eligibility-status,
        approved-by: caller,
        approval-date: block-height,
        expiration-date: expiration-date
      })
    )
    (ok true)
  )
)

;; Add dietary restriction
(define-public (add-dietary-restriction
    (student-id uint)
    (restriction-type (string-ascii 50))
    (severity (string-ascii 20))
    (notes (string-ascii 200))
  )
  (let
    (
      (new-restriction-id (+ (var-get dietary-restriction-id-counter) u1))
      (caller tx-sender)
      (student (unwrap! (map-get? students student-id) ERR-STUDENT-NOT-FOUND))
    )
    ;; Validate caller is administrator or nutrition staff
    (asserts! (or (is-administrator caller) (is-nutrition-staff caller)) ERR-NOT-AUTHORIZED)
    
    ;; Store dietary restriction
    (map-set dietary-restrictions new-restriction-id
      {
        student-id: student-id,
        restriction-type: restriction-type,
        severity: severity,
        notes: notes,
        added-date: block-height,
        verified-by: caller
      }
    )
    
    ;; Link restriction to student
    (map-set student-restrictions
      {student-id: student-id, restriction-id: new-restriction-id}
      true
    )
    
    ;; Increment counter
    (var-set dietary-restriction-id-counter new-restriction-id)
    (ok new-restriction-id)
  )
)

;; Create menu
(define-public (create-menu
    (week-number uint)
    (meal-type (string-ascii 20))
    (day-of-week uint)
    (entree (string-ascii 100))
    (calories uint)
    (sodium uint)
    (protein uint)
  )
  (let
    (
      (new-menu-id (+ (var-get menu-id-counter) u1))
      (caller tx-sender)
      (meets-standards (meets-nutrition-standards calories sodium))
    )
    ;; Validate caller is nutrition staff
    (asserts! (is-nutrition-staff caller) ERR-NOT-AUTHORIZED)
    ;; Validate meal type
    (asserts! (is-valid-meal-type meal-type) ERR-INVALID-ELIGIBILITY)
    ;; Validate day of week (1-5 for weekdays)
    (asserts! (and (>= day-of-week u1) (<= day-of-week u5)) ERR-INVALID-DATE)
    
    ;; Store menu
    (map-set menus new-menu-id
      {
        week-number: week-number,
        meal-type: meal-type,
        day-of-week: day-of-week,
        entree: entree,
        calories: calories,
        sodium: sodium,
        protein: protein,
        meets-standards: meets-standards,
        created-by: caller,
        created-date: block-height
      }
    )
    
    ;; Increment counter
    (var-set menu-id-counter new-menu-id)
    (ok new-menu-id)
  )
)

;; Record meal served
(define-public (record-meal-served
    (student-id uint)
    (menu-id uint)
    (meal-date uint)
    (accommodations-provided bool)
  )
  (let
    (
      (new-meal-id (+ (var-get meal-id-counter) u1))
      (caller tx-sender)
      (student (unwrap! (map-get? students student-id) ERR-STUDENT-NOT-FOUND))
      (menu (unwrap! (map-get? menus menu-id) ERR-MENU-NOT-FOUND))
    )
    ;; Validate caller is nutrition staff
    (asserts! (is-nutrition-staff caller) ERR-NOT-AUTHORIZED)
    ;; Validate student eligibility is not expired
    (asserts! (> (get expiration-date student) block-height) ERR-EXPIRED-ELIGIBILITY)
    ;; Validate student is active
    (asserts! (get is-active student) ERR-INVALID-ELIGIBILITY)
    
    ;; Record meal served
    (map-set meals-served new-meal-id
      {
        student-id: student-id,
        menu-id: menu-id,
        meal-date: meal-date,
        meal-type: (get meal-type menu),
        eligibility-at-service: (get eligibility-status student),
        accommodations-provided: accommodations-provided,
        recorded-by: caller
      }
    )
    
    ;; Update student meal count
    (map-set students student-id
      (merge student {
        total-meals-received: (+ (get total-meals-received student) u1)
      })
    )
    
    ;; Increment counter
    (var-set meal-id-counter new-meal-id)
    (ok new-meal-id)
  )
)

;; Submit reimbursement claim
(define-public (submit-reimbursement
    (month uint)
    (year uint)
    (free-breakfast-count uint)
    (free-lunch-count uint)
    (reduced-breakfast-count uint)
    (reduced-lunch-count uint)
    (paid-breakfast-count uint)
    (paid-lunch-count uint)
  )
  (let
    (
      (new-reimbursement-id (+ (var-get reimbursement-id-counter) u1))
      (caller tx-sender)
      (total-amount (calculate-reimbursement-total
        free-breakfast-count
        free-lunch-count
        reduced-breakfast-count
        reduced-lunch-count
        paid-breakfast-count
        paid-lunch-count
      ))
    )
    ;; Validate caller is administrator
    (asserts! (is-administrator caller) ERR-NOT-AUTHORIZED)
    ;; Validate month and year
    (asserts! (and (>= month u1) (<= month u12)) ERR-INVALID-DATE)
    (asserts! (> year u2020) ERR-INVALID-DATE)
    
    ;; Store reimbursement claim
    (map-set reimbursements new-reimbursement-id
      {
        month: month,
        year: year,
        free-breakfast-count: free-breakfast-count,
        free-lunch-count: free-lunch-count,
        reduced-breakfast-count: reduced-breakfast-count,
        reduced-lunch-count: reduced-lunch-count,
        paid-breakfast-count: paid-breakfast-count,
        paid-lunch-count: paid-lunch-count,
        total-amount: total-amount,
        submitted-by: caller,
        submitted-date: block-height,
        is-processed: false
      }
    )
    
    ;; Increment counter
    (var-set reimbursement-id-counter new-reimbursement-id)
    (ok new-reimbursement-id)
  )
)

;; Process reimbursement
(define-public (process-reimbursement (reimbursement-id uint))
  (let
    (
      (reimbursement (unwrap! (map-get? reimbursements reimbursement-id) ERR-MEAL-NOT-FOUND))
      (caller tx-sender)
    )
    ;; Validate caller is administrator
    (asserts! (is-administrator caller) ERR-NOT-AUTHORIZED)
    ;; Check not already processed
    (asserts! (not (get is-processed reimbursement)) ERR-REIMBURSEMENT-EXISTS)
    
    ;; Mark as processed
    (map-set reimbursements reimbursement-id
      (merge reimbursement {is-processed: true})
    )
    (ok true)
  )
)

;; Deactivate student
(define-public (deactivate-student (student-id uint))
  (let
    (
      (student (unwrap! (map-get? students student-id) ERR-STUDENT-NOT-FOUND))
      (caller tx-sender)
    )
    ;; Validate caller is administrator
    (asserts! (is-administrator caller) ERR-NOT-AUTHORIZED)
    
    ;; Deactivate student
    (map-set students student-id
      (merge student {is-active: false})
    )
    (ok true)
  )
)

;; Add program administrator
(define-public (add-administrator (admin principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set program-administrators admin true)
    (ok true)
  )
)

;; Remove program administrator
(define-public (remove-administrator (admin principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set program-administrators admin false)
    (ok true)
  )
)

;; Add nutrition staff
(define-public (add-nutrition-staff (staff principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set nutrition-staff staff true)
    (ok true)
  )
)

;; Remove nutrition staff
(define-public (remove-nutrition-staff (staff principal))
  (begin
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (map-set nutrition-staff staff false)
    (ok true)
  )
)

