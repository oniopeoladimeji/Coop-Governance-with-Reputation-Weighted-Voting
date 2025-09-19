(define-constant ERR-NOT-MEMBER (err u100))
(define-constant ERR-ALREADY-MEMBER (err u101))
(define-constant ERR-NOT-AUTHORIZED (err u102))
(define-constant ERR-INVALID-PROPOSAL (err u103))
(define-constant ERR-ALREADY-VOTED (err u104))
(define-constant ERR-VOTING-CLOSED (err u105))
(define-constant ERR-PROPOSAL-NOT-FOUND (err u106))
(define-constant ERR-INSUFFICIENT-REPUTATION (err u107))

(define-constant CONTRACT-OWNER tx-sender)
(define-constant MIN-REPUTATION u10)
(define-constant VOTING-PERIOD u144)

(define-data-var proposal-counter uint u0)

(define-map members
  { address: principal }
  { 
    reputation: uint,
    joined-at: uint,
    proposals-created: uint,
    votes-cast: uint,
    active: bool
  }
)

(define-map proposals
  { id: uint }
  {
    title: (string-ascii 100),
    description: (string-ascii 500),
    proposer: principal,
    created-at: uint,
    voting-ends: uint,
    yes-votes: uint,
    no-votes: uint,
    executed: bool,
    active: bool
  }
)

(define-map votes
  { proposal-id: uint, voter: principal }
  {
    vote: bool,
    weight: uint,
    timestamp: uint
  }
)

(define-private (get-member-reputation (address principal))
  (default-to u0 
    (get reputation (map-get? members { address: address }))
  )
)

(define-private (is-member (address principal))
  (is-some (map-get? members { address: address }))
)

(define-private (calculate-participation-bonus (member-data {reputation: uint, joined-at: uint, proposals-created: uint, votes-cast: uint, active: bool}))
  (+ 
    (* (get proposals-created member-data) u5)
    (* (get votes-cast member-data) u2)
    (if (> (- stacks-block-height (get joined-at member-data)) u1000) u20 u0)
  )
)

(define-public (join-coop)
  (begin
    (asserts! (not (is-member tx-sender)) ERR-ALREADY-MEMBER)
    (map-set members
      { address: tx-sender }
      {
        reputation: u50,
        joined-at: stacks-block-height,
        proposals-created: u0,
        votes-cast: u0,
        active: true
      }
    )
    (ok true)
  )
)

(define-public (update-reputation (member principal) (points uint))
  (let (
    (current-member (unwrap! (map-get? members { address: member }) ERR-NOT-MEMBER))
  )
    (asserts! (or (is-eq tx-sender CONTRACT-OWNER) (is-eq tx-sender member)) ERR-NOT-AUTHORIZED)
    (map-set members
      { address: member }
      (merge current-member { 
        reputation: (+ (get reputation current-member) points)
      })
    )
    (ok true)
  )
)

(define-public (create-proposal (title (string-ascii 100)) (description (string-ascii 500)))
  (let (
    (proposal-id (+ (var-get proposal-counter) u1))
    (member-data (unwrap! (map-get? members { address: tx-sender }) ERR-NOT-MEMBER))
  )
    (asserts! (>= (get reputation member-data) MIN-REPUTATION) ERR-INSUFFICIENT-REPUTATION)
    (asserts! (get active member-data) ERR-NOT-AUTHORIZED)
    
    (map-set proposals
      { id: proposal-id }
      {
        title: title,
        description: description,
        proposer: tx-sender,
        created-at: stacks-block-height,
        voting-ends: (+ stacks-block-height VOTING-PERIOD),
        yes-votes: u0,
        no-votes: u0,
        executed: false,
        active: true
      }
    )
    
    (map-set members
      { address: tx-sender }
      (merge member-data { 
        proposals-created: (+ (get proposals-created member-data) u1),
        reputation: (+ (get reputation member-data) u10)
      })
    )
    
    (var-set proposal-counter proposal-id)
    (ok proposal-id)
  )
)

(define-public (vote (proposal-id uint) (support bool))
  (let (
    (proposal (unwrap! (map-get? proposals { id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
    (member-data (unwrap! (map-get? members { address: tx-sender }) ERR-NOT-MEMBER))
    (voter-weight (+ (get reputation member-data) (calculate-participation-bonus member-data)))
  )
    (asserts! (get active member-data) ERR-NOT-AUTHORIZED)
    (asserts! (get active proposal) ERR-VOTING-CLOSED)
    (asserts! (<= stacks-block-height (get voting-ends proposal)) ERR-VOTING-CLOSED)
    (asserts! (is-none (map-get? votes { proposal-id: proposal-id, voter: tx-sender })) ERR-ALREADY-VOTED)
    
    (map-set votes
      { proposal-id: proposal-id, voter: tx-sender }
      {
        vote: support,
        weight: voter-weight,
        timestamp: stacks-block-height
      }
    )
    
    (map-set proposals
      { id: proposal-id }
      (merge proposal {
        yes-votes: (if support (+ (get yes-votes proposal) voter-weight) (get yes-votes proposal)),
        no-votes: (if (not support) (+ (get no-votes proposal) voter-weight) (get no-votes proposal))
      })
    )
    
    (map-set members
      { address: tx-sender }
      (merge member-data { 
        votes-cast: (+ (get votes-cast member-data) u1),
        reputation: (+ (get reputation member-data) u3)
      })
    )
    
    (ok true)
  )
)

(define-public (execute-proposal (proposal-id uint))
  (let (
    (proposal (unwrap! (map-get? proposals { id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
  )
    (asserts! (> stacks-block-height (get voting-ends proposal)) ERR-VOTING-CLOSED)
    (asserts! (not (get executed proposal)) ERR-INVALID-PROPOSAL)
    (asserts! (> (get yes-votes proposal) (get no-votes proposal)) ERR-INSUFFICIENT-REPUTATION)
    
    (map-set proposals
      { id: proposal-id }
      (merge proposal { executed: true })
    )
    
    (ok true)
  )
)

(define-read-only (get-member-info (address principal))
  (map-get? members { address: address })
)

(define-read-only (get-proposal-info (proposal-id uint))
  (map-get? proposals { id: proposal-id })
)

(define-read-only (get-vote-info (proposal-id uint) (voter principal))
  (map-get? votes { proposal-id: proposal-id, voter: voter })
)

(define-read-only (get-proposal-count)
  (var-get proposal-counter)
)

(define-read-only (calculate-voting-power (address principal))
  (match (map-get? members { address: address })
    member-data (+ (get reputation member-data) (calculate-participation-bonus member-data))
    u0
  )
)
