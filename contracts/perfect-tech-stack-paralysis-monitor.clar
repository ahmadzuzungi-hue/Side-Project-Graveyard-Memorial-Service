;; perfect-tech-stack-paralysis-monitor
;; A contract to count and immortalize days spent in analysis paralysis,
;; debating PostgreSQL vs MongoDB before writing any actual code.
;; Because choosing the perfect stack is more important than shipping.

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u200))
(define-constant ERR_INVALID_DAYS (err u201))
(define-constant ERR_DEBATE_NOT_FOUND (err u202))
(define-constant ERR_DEBATE_ALREADY_CLOSED (err u203))
(define-constant ERR_DEBATE_STILL_ACTIVE (err u204))
(define-constant ERR_USER_NOT_FOUND (err u205))
(define-constant ERR_INVALID_TECH_NAME (err u206))
(define-constant ERR_STACK_NOT_FOUND (err u207))
(define-constant ERR_INVALID_COMPARISON (err u208))

;; Maximum values
(define-constant MAX_DAYS u3650) ;; 10 years max
(define-constant MAX_TECH_NAME_LENGTH u50)
(define-constant MIN_DAYS u1)
(define-constant MAX_COMPARISONS u100)

;; Data Variables
(define-data-var debate-counter uint u0)
(define-data-var stack-decision-counter uint u0)
(define-data-var total-paralysis-days uint u0)
(define-data-var total-users uint u0)

;; Data Maps

;; Store tech stack debate details
(define-map tech-debates
  uint
  {
    user: principal,
    debate-topic: (string-ascii 100),
    tech-option-a: (string-ascii 50),
    tech-option-b: (string-ascii 50),
    days-spent: uint,
    comparisons-made: uint,
    start-block: uint,
    end-block: uint,
    final-decision: (optional (string-ascii 50)),
    is-active: bool,
    decision-changed: bool
  }
)

;; Track user debate statistics
(define-map user-debate-stats
  principal
  {
    total-days-paralyzed: uint,
    active-debates: uint,
    closed-debates: uint,
    stack-changes: uint,
    indecision-score: uint,
    joined-at: uint
  }
)

;; Track stack decision history
(define-map stack-decisions
  uint
  {
    user: principal,
    debate-id: uint,
    old-stack: (optional (string-ascii 50)),
    new-stack: (string-ascii 50),
    reason: (string-ascii 100),
    decision-block: uint,
    is-final: bool
  }
)

;; Map user to their debate IDs
(define-map user-debates
  { user: principal, index: uint }
  uint
)

;; Map user to their stack decision IDs
(define-map user-stack-decisions
  { user: principal, index: uint }
  uint
)

;; Track technology popularity (how often it's debated)
(define-map tech-popularity
  (string-ascii 50)
  uint
)

;; Private Functions

;; Validate days input
(define-private (is-valid-days (days uint))
  (and (>= days MIN_DAYS) (<= days MAX_DAYS))
)

;; Validate tech name
(define-private (is-valid-tech-name (tech-name (string-ascii 50)))
  (> (len tech-name) u0)
)

;; Get next debate ID
(define-private (get-next-debate-id)
  (let ((current-id (var-get debate-counter)))
    (var-set debate-counter (+ current-id u1))
    current-id
  )
)

;; Get next stack decision ID
(define-private (get-next-stack-decision-id)
  (let ((current-id (var-get stack-decision-counter)))
    (var-set stack-decision-counter (+ current-id u1))
    current-id
  )
)

;; Initialize user if new
(define-private (initialize-user (user principal))
  (if (is-none (map-get? user-debate-stats user))
    (begin
      (map-set user-debate-stats user {
        total-days-paralyzed: u0,
        active-debates: u0,
        closed-debates: u0,
        stack-changes: u0,
        indecision-score: u0,
        joined-at: stacks-block-height
      })
      (var-set total-users (+ (var-get total-users) u1))
      true
    )
    false
  )
)

;; Update tech popularity counter
(define-private (increment-tech-popularity (tech-name (string-ascii 50)))
  (let (
    (current-count (default-to u0 (map-get? tech-popularity tech-name)))
  )
    (map-set tech-popularity tech-name (+ current-count u1))
    true
  )
)

;; Calculate indecision score
(define-private (calculate-indecision (days uint) (comparisons uint))
  ;; Higher score = more indecision
  (+ (* days u10) (* comparisons u5))
)

;; Public Functions

;; Start a new tech stack debate
(define-public (start-tech-debate
    (debate-topic (string-ascii 100))
    (tech-option-a (string-ascii 50))
    (tech-option-b (string-ascii 50))
  )
  (let (
    (debate-id (get-next-debate-id))
    (user tx-sender)
  )
    ;; Validate inputs
    (asserts! (is-valid-tech-name tech-option-a) ERR_INVALID_TECH_NAME)
    (asserts! (is-valid-tech-name tech-option-b) ERR_INVALID_TECH_NAME)
    (asserts! (> (len debate-topic) u0) ERR_INVALID_COMPARISON)
    
    ;; Initialize user if new
    (initialize-user user)
    
    ;; Create the debate
    (map-set tech-debates debate-id {
      user: user,
      debate-topic: debate-topic,
      tech-option-a: tech-option-a,
      tech-option-b: tech-option-b,
      days-spent: u0,
      comparisons-made: u0,
      start-block: stacks-block-height,
      end-block: u0,
      final-decision: none,
      is-active: true,
      decision-changed: false
    })
    
    ;; Update tech popularity
    (increment-tech-popularity tech-option-a)
    (increment-tech-popularity tech-option-b)
    
    ;; Update user stats
    (let ((stats (unwrap! (map-get? user-debate-stats user) ERR_USER_NOT_FOUND)))
      (map-set user-debate-stats user
        (merge stats { active-debates: (+ (get active-debates stats) u1) })
      )
      (map-set user-debates
        { user: user, index: (+ (get active-debates stats) (get closed-debates stats)) }
        debate-id
      )
    )
    
    (ok debate-id)
  )
)

;; Add comparison activity to an active debate
(define-public (add-comparison (debate-id uint) (additional-days uint))
  (let (
    (debate (unwrap! (map-get? tech-debates debate-id) ERR_DEBATE_NOT_FOUND))
  )
    ;; Validate
    (asserts! (is-eq (get user debate) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (get is-active debate) ERR_DEBATE_ALREADY_CLOSED)
    (asserts! (is-valid-days additional-days) ERR_INVALID_DAYS)
    
    ;; Update debate
    (map-set tech-debates debate-id
      (merge debate {
        days-spent: (+ (get days-spent debate) additional-days),
        comparisons-made: (+ (get comparisons-made debate) u1)
      })
    )
    
    ;; Update user stats
    (let ((stats (unwrap! (map-get? user-debate-stats tx-sender) ERR_USER_NOT_FOUND)))
      (map-set user-debate-stats tx-sender
        (merge stats {
          total-days-paralyzed: (+ (get total-days-paralyzed stats) additional-days),
          indecision-score: (+ (get indecision-score stats) (calculate-indecision additional-days u1))
        })
      )
    )
    
    ;; Update global counter
    (var-set total-paralysis-days (+ (var-get total-paralysis-days) additional-days))
    
    (ok true)
  )
)

;; End a debate with a final decision
(define-public (end-tech-debate (debate-id uint) (final-decision (string-ascii 50)))
  (let (
    (debate (unwrap! (map-get? tech-debates debate-id) ERR_DEBATE_NOT_FOUND))
  )
    ;; Validate
    (asserts! (is-eq (get user debate) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (get is-active debate) ERR_DEBATE_ALREADY_CLOSED)
    (asserts! (is-valid-tech-name final-decision) ERR_INVALID_TECH_NAME)
    
    ;; Update debate
    (map-set tech-debates debate-id
      (merge debate {
        is-active: false,
        end-block: stacks-block-height,
        final-decision: (some final-decision)
      })
    )
    
    ;; Update user stats
    (let ((stats (unwrap! (map-get? user-debate-stats tx-sender) ERR_USER_NOT_FOUND)))
      (map-set user-debate-stats tx-sender
        (merge stats {
          active-debates: (- (get active-debates stats) u1),
          closed-debates: (+ (get closed-debates stats) u1)
        })
      )
    )
    
    (ok true)
  )
)

;; Record a stack change decision
(define-public (record-stack-change
    (debate-id uint)
    (old-stack (optional (string-ascii 50)))
    (new-stack (string-ascii 50))
    (reason (string-ascii 100))
  )
  (let (
    (decision-id (get-next-stack-decision-id))
    (user tx-sender)
  )
    ;; Validate
    (asserts! (is-valid-tech-name new-stack) ERR_INVALID_TECH_NAME)
    
    ;; Store decision
    (map-set stack-decisions decision-id {
      user: user,
      debate-id: debate-id,
      old-stack: old-stack,
      new-stack: new-stack,
      reason: reason,
      decision-block: stacks-block-height,
      is-final: false
    })
    
    ;; Update user stats
    (let ((stats (unwrap! (map-get? user-debate-stats user) ERR_USER_NOT_FOUND)))
      (map-set user-debate-stats user
        (merge stats { stack-changes: (+ (get stack-changes stats) u1) })
      )
      (map-set user-stack-decisions
        { user: user, index: (get stack-changes stats) }
        decision-id
      )
    )
    
    ;; Mark debate as decision changed
    (match (map-get? tech-debates debate-id)
      debate (map-set tech-debates debate-id
                (merge debate { decision-changed: true }))
      true
    )
    
    (ok decision-id)
  )
)

;; Read-only Functions

;; Get total paralysis days globally
(define-read-only (get-total-paralysis-days)
  (ok (var-get total-paralysis-days))
)

;; Get total debates count
(define-read-only (get-total-debates)
  (ok (var-get debate-counter))
)

;; Get total users
(define-read-only (get-total-users)
  (ok (var-get total-users))
)

;; Get debate by ID
(define-read-only (get-debate-by-id (debate-id uint))
  (ok (map-get? tech-debates debate-id))
)

;; Get user debate statistics
(define-read-only (get-user-debate-stats (user principal))
  (ok (map-get? user-debate-stats user))
)

;; Get user debate at index
(define-read-only (get-user-debate-at-index (user principal) (index uint))
  (ok (map-get? user-debates { user: user, index: index }))
)

;; Get stack decision by ID
(define-read-only (get-stack-decision-by-id (decision-id uint))
  (ok (map-get? stack-decisions decision-id))
)

;; Calculate decision fatigue score
(define-read-only (calculate-decision-fatigue-score (user principal))
  (let (
    (stats (unwrap! (map-get? user-debate-stats user) ERR_USER_NOT_FOUND))
    (days (get total-days-paralyzed stats))
    (changes (get stack-changes stats))
    (active (get active-debates stats))
  )
    ;; Fatigue = days + (changes * 20) + (active debates * 10)
    (ok (+ days (+ (* changes u20) (* active u10))))
  )
)

;; Get technology popularity
(define-read-only (get-tech-popularity (tech-name (string-ascii 50)))
  (ok (default-to u0 (map-get? tech-popularity tech-name)))
)

;; Get average days per debate for user
(define-read-only (get-average-days-per-debate (user principal))
  (let (
    (stats (unwrap! (map-get? user-debate-stats user) ERR_USER_NOT_FOUND))
    (total-days (get total-days-paralyzed stats))
    (total-debates (+ (get active-debates stats) (get closed-debates stats)))
  )
    (if (> total-debates u0)
      (ok (/ total-days total-debates))
      (ok u0)
    )
  )
)

;; Check if user is productive (less than 7 days average per debate)
(define-read-only (is-productive-debater (user principal))
  (let (
    (stats (unwrap! (map-get? user-debate-stats user) ERR_USER_NOT_FOUND))
    (total-days (get total-days-paralyzed stats))
    (total-debates (+ (get active-debates stats) (get closed-debates stats)))
  )
    (if (> total-debates u0)
      (ok (< (/ total-days total-debates) u7))
      (ok true)
    )
  )
)

;; Get global average paralysis days
(define-read-only (get-global-average-paralysis)
  (let (
    (total-days (var-get total-paralysis-days))
    (total-users-count (var-get total-users))
  )
    (if (> total-users-count u0)
      (ok (/ total-days total-users-count))
      (ok u0)
    )
  )
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok CONTRACT_OWNER)
)

;; Calculate productivity loss (assuming 1 day paralysis = 5 days of lost productivity)
(define-read-only (calculate-productivity-loss (user principal))
  (let (
    (stats (unwrap! (map-get? user-debate-stats user) ERR_USER_NOT_FOUND))
    (days (get total-days-paralyzed stats))
  )
    (ok (* days u5))
  )
)

;; title: perfect-tech-stack-paralysis-monitor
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

