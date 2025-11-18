(define-constant ERR-NOT-AUTHORIZED (err u300))
(define-constant ERR-INVALID-CATEGORY (err u301))
(define-constant ERR-CATEGORY-EXISTS (err u302))
(define-constant ERR-INVALID-PRIORITY (err u303))

(define-constant CONTRACT-OWNER tx-sender)
(define-constant MAX-CATEGORIES u20)

(define-data-var category-counter uint u0)

(define-map categories
  { id: uint }
  {
    name: (string-ascii 50),
    description: (string-ascii 200),
    min-quorum: uint,
    active: bool,
    created-at: uint
  }
)

(define-map category-names
  { name: (string-ascii 50) }
  { id: uint }
)

(define-map proposal-metadata
  { proposal-id: uint }
  {
    category-id: uint,
    priority: uint,
    tagged-at: uint
  }
)

(define-map category-stats
  { category-id: uint }
  { total-proposals: uint, executed-proposals: uint }
)

(define-public (create-category (name (string-ascii 50)) (description (string-ascii 200)) (min-quorum uint))
  (let (
    (category-id (+ (var-get category-counter) u1))
  )
    (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
    (asserts! (< (var-get category-counter) MAX-CATEGORIES) ERR-INVALID-CATEGORY)
    (asserts! (is-none (map-get? category-names { name: name })) ERR-CATEGORY-EXISTS)
    
    (map-set categories { id: category-id }
      { name: name, description: description, min-quorum: min-quorum, active: true, created-at: stacks-block-height })
    (map-set category-names { name: name } { id: category-id })
    (var-set category-counter category-id)
    (ok category-id)
  )
)

(define-public (tag-proposal (proposal-id uint) (category-id uint) (priority uint))
  (let (
    (category (unwrap! (map-get? categories { id: category-id }) ERR-INVALID-CATEGORY))
  )
    (asserts! (get active category) ERR-INVALID-CATEGORY)
    (asserts! (<= priority u3) ERR-INVALID-PRIORITY)
    
    (map-set proposal-metadata { proposal-id: proposal-id }
      { category-id: category-id, priority: priority, tagged-at: stacks-block-height })
    (map-set category-stats { category-id: category-id }
      { total-proposals: (+ (default-to u0 (get total-proposals (map-get? category-stats { category-id: category-id }))) u1),
        executed-proposals: (default-to u0 (get executed-proposals (map-get? category-stats { category-id: category-id }))) })
    (ok true)
  )
)

(define-read-only (get-category (category-id uint))
  (map-get? categories { id: category-id })
)

(define-read-only (get-proposal-category (proposal-id uint))
  (map-get? proposal-metadata { proposal-id: proposal-id })
)

(define-read-only (get-category-stats (category-id uint))
  (map-get? category-stats { category-id: category-id })
)
