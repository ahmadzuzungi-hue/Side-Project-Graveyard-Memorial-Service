;; monetization-strategy-premature-optimizer
;; A contract to track and memorialize time spent perfecting monetization strategies
;; for applications with zero users. Because planning how to make money is easier
;; than actually building something people want.

;; Constants
(define-constant CONTRACT_OWNER tx-sender)
(define-constant ERR_UNAUTHORIZED (err u100))
(define-constant ERR_INVALID_HOURS (err u101))
(define-constant ERR_INVALID_EFFORT_ID (err u102))
(define-constant ERR_EFFORT_NOT_FOUND (err u103))
(define-constant ERR_INVALID_STRATEGY (err u104))
(define-constant ERR_USER_NOT_FOUND (err u105))
(define-constant ERR_ALREADY_EXISTS (err u106))
(define-constant ERR_INSUFFICIENT_BALANCE (err u107))

;; Maximum values for validation
(define-constant MAX_HOURS u10000)
(define-constant MAX_STRATEGY_LENGTH u100)
(define-constant MIN_HOURS u1)

;; Data Variables
(define-data-var effort-counter uint u0)
(define-data-var total-wasted-hours uint u0)
(define-data-var total-users uint u0)

;; Data Maps

;; Store monetization effort details
(define-map monetization-efforts
  uint
  {
    user: principal,
    strategy-name: (string-ascii 100),
    hours-spent: uint,
    pricing-tiers: uint,
    revenue-models-considered: uint,
    block-height: uint,
    timestamp: uint,
    is-active: bool
  }
)

;; Track user statistics
(define-map user-stats
  principal
  {
    total-hours: uint,
    effort-count: uint,
    strategies-tried: uint,
    first-effort-id: uint,
    last-effort-id: uint,
    joined-at: uint
  }
)

;; Map user to their effort IDs
(define-map user-efforts
  { user: principal, index: uint }
  uint
)

;; Track strategy names to prevent duplicates per user
(define-map user-strategy-names
  { user: principal, strategy: (string-ascii 100) }
  bool
)

;; Track global statistics
(define-map global-stats
  (string-ascii 20)
  uint
)

;; Private Functions

;; Validate hours input
(define-private (is-valid-hours (hours uint))
  (and (>= hours MIN_HOURS) (<= hours MAX_HOURS))
)

;; Validate strategy name
(define-private (is-valid-strategy (strategy (string-ascii 100)))
  (> (len strategy) u0)
)

;; Get next effort ID
(define-private (get-next-effort-id)
  (let ((current-id (var-get effort-counter)))
    (var-set effort-counter (+ current-id u1))
    current-id
  )
)

;; Initialize user if new
(define-private (initialize-user (user principal))
  (if (is-none (map-get? user-stats user))
    (begin
      (map-set user-stats user {
        total-hours: u0,
        effort-count: u0,
        strategies-tried: u0,
        first-effort-id: u0,
        last-effort-id: u0,
        joined-at: stacks-block-height
      })
      (var-set total-users (+ (var-get total-users) u1))
      true
    )
    false
  )
)

;; Update user statistics
(define-private (update-user-stats (user principal) (hours uint) (effort-id uint))
  (let (
    (stats (unwrap! (map-get? user-stats user) false))
  )
    (map-set user-stats user {
      total-hours: (+ (get total-hours stats) hours),
      effort-count: (+ (get effort-count stats) u1),
      strategies-tried: (+ (get strategies-tried stats) u1),
      first-effort-id: (if (is-eq (get effort-count stats) u0) effort-id (get first-effort-id stats)),
      last-effort-id: effort-id,
      joined-at: (get joined-at stats)
    })
    true
  )
)

;; Public Functions

;; Record a new monetization effort
(define-public (record-monetization-effort
    (strategy-name (string-ascii 100))
    (hours-spent uint)
    (pricing-tiers uint)
    (revenue-models uint)
  )
  (let (
    (effort-id (get-next-effort-id))
    (user tx-sender)
  )
    ;; Validate inputs
    (asserts! (is-valid-hours hours-spent) ERR_INVALID_HOURS)
    (asserts! (is-valid-strategy strategy-name) ERR_INVALID_STRATEGY)
    
    ;; Check if strategy name already used by this user
    (asserts! (is-none (map-get? user-strategy-names { user: user, strategy: strategy-name })) ERR_ALREADY_EXISTS)
    
    ;; Initialize user if new
    (initialize-user user)
    
    ;; Store the effort
    (map-set monetization-efforts effort-id {
      user: user,
      strategy-name: strategy-name,
      hours-spent: hours-spent,
      pricing-tiers: pricing-tiers,
      revenue-models-considered: revenue-models,
      block-height: stacks-block-height,
      timestamp: stacks-block-height,
      is-active: true
    })
    
    ;; Mark strategy as used
    (map-set user-strategy-names { user: user, strategy: strategy-name } true)
    
    ;; Update user stats
    (update-user-stats user hours-spent effort-id)
    
    ;; Update global stats
    (var-set total-wasted-hours (+ (var-get total-wasted-hours) hours-spent))
    
    ;; Store effort ID for user
    (let ((stats (unwrap! (map-get? user-stats user) ERR_USER_NOT_FOUND)))
      (map-set user-efforts 
        { user: user, index: (- (get effort-count stats) u1) }
        effort-id
      )
    )
    
    (ok effort-id)
  )
)

;; Deactivate an effort
(define-public (deactivate-effort (effort-id uint))
  (let (
    (effort (unwrap! (map-get? monetization-efforts effort-id) ERR_EFFORT_NOT_FOUND))
  )
    (asserts! (is-eq (get user effort) tx-sender) ERR_UNAUTHORIZED)
    (asserts! (get is-active effort) ERR_INVALID_EFFORT_ID)
    
    (map-set monetization-efforts effort-id
      (merge effort { is-active: false })
    )
    (ok true)
  )
)

;; Read-only Functions

;; Get total hours wasted globally
(define-read-only (get-total-wasted-hours)
  (ok (var-get total-wasted-hours))
)

;; Get total number of users
(define-read-only (get-total-users)
  (ok (var-get total-users))
)

;; Get total number of efforts
(define-read-only (get-total-efforts)
  (ok (var-get effort-counter))
)

;; Get effort details by ID
(define-read-only (get-effort-by-id (effort-id uint))
  (ok (map-get? monetization-efforts effort-id))
)

;; Get user statistics
(define-read-only (get-user-stats (user principal))
  (ok (map-get? user-stats user))
)

;; Get specific user effort by index
(define-read-only (get-user-effort-at-index (user principal) (index uint))
  (ok (map-get? user-efforts { user: user, index: index }))
)

;; Calculate wasted potential score
(define-read-only (calculate-wasted-potential (user principal))
  (let (
    (stats (unwrap! (map-get? user-stats user) ERR_USER_NOT_FOUND))
    (hours (get total-hours stats))
    (strategies (get strategies-tried stats))
  )
    ;; Score = hours * strategies (higher = more wasted potential)
    (ok (* hours strategies))
  )
)

;; Get average hours per effort for a user
(define-read-only (get-average-hours-per-effort (user principal))
  (let (
    (stats (unwrap! (map-get? user-stats user) ERR_USER_NOT_FOUND))
    (total-hours (get total-hours stats))
    (effort-count (get effort-count stats))
  )
    (if (> effort-count u0)
      (ok (/ total-hours effort-count))
      (ok u0)
    )
  )
)

;; Check if user has used a strategy name
(define-read-only (has-used-strategy (user principal) (strategy (string-ascii 100)))
  (ok (is-some (map-get? user-strategy-names { user: user, strategy: strategy })))
)

;; Get contract owner
(define-read-only (get-contract-owner)
  (ok CONTRACT_OWNER)
)

;; Calculate opportunity cost (hours that could have been spent building)
(define-read-only (calculate-opportunity-cost (user principal))
  (let (
    (stats (unwrap! (map-get? user-stats user) ERR_USER_NOT_FOUND))
    (hours (get total-hours stats))
  )
    ;; Assuming 1 hour of planning = 3 hours of actual building lost
    (ok (* hours u3))
  )
)

;; Get global average hours wasted
(define-read-only (get-global-average-hours)
  (let (
    (total-hours (var-get total-wasted-hours))
    (total-users-count (var-get total-users))
  )
    (if (> total-users-count u0)
      (ok (/ total-hours total-users-count))
      (ok u0)
    )
  )
)

;; title: monetization-strategy-premature-optimizer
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

