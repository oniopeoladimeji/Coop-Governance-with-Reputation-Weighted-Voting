(define-constant ERR-NOT-MEMBER (err u200))
(define-constant ERR-SELF-DELEGATE (err u201))
(define-constant ERR-NOT-DELEGATING (err u202))

(define-map delegations
  { delegator: principal }
  { 
    delegate: principal,
    delegated-at: uint,
    active: bool
  }
)

(define-map delegated-power
  { delegate: principal }
  { total-delegators: uint }
)

(define-private (is-valid-member (address principal))
  (is-some (contract-call? .Coop-Governance-with-Reputation get-member-info address))
)

(define-public (delegate-vote (delegate principal))
  (let (
    (existing-delegation (map-get? delegations { delegator: tx-sender }))
  )
    (asserts! (is-valid-member tx-sender) ERR-NOT-MEMBER)
    (asserts! (is-valid-member delegate) ERR-NOT-MEMBER)
    (asserts! (not (is-eq tx-sender delegate)) ERR-SELF-DELEGATE)
    
    (match existing-delegation
      old-delegation
        (map-set delegated-power
          { delegate: (get delegate old-delegation) }
          { total-delegators: (- (default-to u0 
            (get total-delegators (map-get? delegated-power { delegate: (get delegate old-delegation) }))) u1) }
        )
      true
    )
    
    (map-set delegations
      { delegator: tx-sender }
      { delegate: delegate, delegated-at: stacks-block-height, active: true }
    )
    
    (map-set delegated-power
      { delegate: delegate }
      { total-delegators: (+ (default-to u0 
        (get total-delegators (map-get? delegated-power { delegate: delegate }))) u1) }
    )
    (ok true)
  )
)

(define-public (undelegate-vote)
  (let (
    (delegation (unwrap! (map-get? delegations { delegator: tx-sender }) ERR-NOT-DELEGATING))
  )
    (asserts! (get active delegation) ERR-NOT-DELEGATING)
    
    (map-set delegations
      { delegator: tx-sender }
      (merge delegation { active: false })
    )
    
    (map-set delegated-power
      { delegate: (get delegate delegation) }
      { total-delegators: (- (default-to u1 
        (get total-delegators (map-get? delegated-power { delegate: (get delegate delegation) }))) u1) }
    )
    (ok true)
  )
)

(define-read-only (get-delegation (delegator principal))
  (map-get? delegations { delegator: delegator })
)

(define-read-only (get-delegated-count (delegate principal))
  (default-to u0 
    (get total-delegators (map-get? delegated-power { delegate: delegate }))
  )
)

(define-read-only (is-delegating (address principal))
  (match (map-get? delegations { delegator: address })
    delegation-data (get active delegation-data)
    false
  )
)
