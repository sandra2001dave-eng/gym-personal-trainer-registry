;; title: gym_personal_trainer_registry
;; version: 1.0.0
;; summary: Smart contract for Gym Personal Trainer Registry

(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u403)
(define-constant ERR-ALREADY-EXISTS u409)
(define-constant ERR-INVALID-INPUT u400)

(define-data-var next-trainer-id uint u1)

(define-map trainers
  { trainer-id: uint }
  {
    owner: principal,
    name: (string-ascii 100),
    specialization: (string-ascii 100),
    hourly-rate: uint,
    certification: (string-ascii 100),
    is-active: bool,
    created-at: uint,
    updated-at: uint
  }
)

(define-map trainer-by-owner
  { owner: principal }
  { trainer-id: uint }
)

(define-map certifications
  { trainer-id: uint }
  {
    cert-name: (string-ascii 100),
    issued-date: uint
  }
)

(define-read-only (get-trainer-by-id (trainer-id uint))
  (map-get? trainers { trainer-id: trainer-id })
)

(define-read-only (get-trainer-by-owner (owner principal))
  (map-get? trainer-by-owner { owner: owner })
)

(define-read-only (is-trainer-active (trainer-id uint))
  (match (map-get? trainers { trainer-id: trainer-id })
    trainer (ok (get is-active trainer))
    (err ERR-NOT-FOUND)
  )
)

(define-public (register-trainer (name (string-ascii 100)) (specialization (string-ascii 100)) (hourly-rate uint) (certification (string-ascii 100)))
  (let
    (
      (new-id (var-get next-trainer-id))
    )
    (if (> hourly-rate u0)
      (begin
        (map-set trainers
          { trainer-id: new-id }
          {
            owner: tx-sender,
            name: name,
            specialization: specialization,
            hourly-rate: hourly-rate,
            certification: certification,
            is-active: true,
            created-at: burn-block-height,
            updated-at: burn-block-height
          }
        )
        (map-set trainer-by-owner
          { owner: tx-sender }
          { trainer-id: new-id }
        )
        (var-set next-trainer-id (+ new-id u1))
        (ok new-id)
      )
      (err ERR-INVALID-INPUT)
    )
  )
)

(define-public (update-trainer (trainer-id uint) (hourly-rate uint) (specialization (string-ascii 100)))
  (match (map-get? trainers { trainer-id: trainer-id })
    trainer
      (if (is-eq (get owner trainer) tx-sender)
        (begin
          (map-set trainers
            { trainer-id: trainer-id }
            (merge trainer { hourly-rate: hourly-rate, specialization: specialization, updated-at: burn-block-height })
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
    (err ERR-NOT-FOUND)
  )
)

(define-public (deactivate-trainer (trainer-id uint))
  (match (map-get? trainers { trainer-id: trainer-id })
    trainer
      (if (is-eq (get owner trainer) tx-sender)
        (begin
          (map-set trainers
            { trainer-id: trainer-id }
            (merge trainer { is-active: false, updated-at: burn-block-height })
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
    (err ERR-NOT-FOUND)
  )
)

(define-public (add-certification (trainer-id uint) (cert-name (string-ascii 100)))
  (match (map-get? trainers { trainer-id: trainer-id })
    trainer
      (if (is-eq (get owner trainer) tx-sender)
        (begin
          (map-set certifications
            { trainer-id: trainer-id }
            { cert-name: cert-name, issued-date: burn-block-height }
          )
          (ok true)
        )
        (err ERR-UNAUTHORIZED)
      )
    (err ERR-NOT-FOUND)
  )
)
