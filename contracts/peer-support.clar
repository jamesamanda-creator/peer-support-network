;; Peer Support Network Contract
;; Facilitates anonymous peer support connections and reputation system

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u200))
(define-constant err-not-found (err u201))
(define-constant err-unauthorized (err u202))
(define-constant err-invalid-rating (err u203))
(define-constant err-already-matched (err u204))

;; Data Variables
(define-data-var next-support-id uint u1)
(define-data-var matching-fee uint u1000) ;; in microSTX

;; Data Maps
(define-map support-requests
  { request-id: uint }
  {
    requester: principal,
    support-type: (string-ascii 50),
    experience-level: uint,
    availability-hash: (buff 32),
    status: (string-ascii 20),
    created-at: uint
  }
)

(define-map peer-supporters
  { supporter: principal }
  {
    specialties: (list 5 (string-ascii 50)),
    experience-years: uint,
    rating-sum: uint,
    rating-count: uint,
    active: bool
  }
)

(define-map support-matches
  { match-id: uint }
  {
    requester: principal,
    supporter: principal,
    request-id: uint,
    matched-at: uint,
    status: (string-ascii 20)
  }
)

(define-map support-ratings
  { requester: principal, supporter: principal }
  {
    rating: uint,
    feedback-hash: (buff 32),
    rated-at: uint
  }
)

;; Supporter Registration Functions
(define-public (register-supporter (specialties (list 5 (string-ascii 50))) (experience-years uint))
  (begin
    (map-set peer-supporters
      { supporter: tx-sender }
      {
        specialties: specialties,
        experience-years: experience-years,
        rating-sum: u0,
        rating-count: u0,
        active: true
      }
    )
    (ok true)
  )
)

(define-public (update-supporter-status (active bool))
  (let
    (
      (supporter-data (unwrap! (map-get? peer-supporters { supporter: tx-sender }) err-not-found))
    )
    (map-set peer-supporters
      { supporter: tx-sender }
      (merge supporter-data { active: active })
    )
    (ok true)
  )
)

;; Support Request Functions
(define-public (create-support-request (support-type (string-ascii 50)) (experience-level uint) (availability-hash (buff 32)))
  (let
    (
      (request-id (var-get next-support-id))
    )
    (try! (stx-transfer? (var-get matching-fee) tx-sender (as-contract tx-sender)))
    (map-set support-requests
      { request-id: request-id }
      {
        requester: tx-sender,
        support-type: support-type,
        experience-level: experience-level,
        availability-hash: availability-hash,
        status: "open",
        created-at: stacks-block-height
      }
    )
    (var-set next-support-id (+ request-id u1))
    (ok request-id)
  )
)

(define-public (match-supporter (request-id uint) (supporter principal))
  (let
    (
      (request (unwrap! (map-get? support-requests { request-id: request-id }) err-not-found))
      (supporter-data (unwrap! (map-get? peer-supporters { supporter: supporter }) err-not-found))
      (match-id (var-get next-support-id))
    )
    (asserts! (is-eq tx-sender (get requester request)) err-unauthorized)
    (asserts! (is-eq (get status request) "open") err-already-matched)
    (asserts! (get active supporter-data) err-unauthorized)
    
    ;; Update request status
    (map-set support-requests
      { request-id: request-id }
      (merge request { status: "matched" })
    )
    
    ;; Create match record
    (map-set support-matches
      { match-id: match-id }
      {
        requester: tx-sender,
        supporter: supporter,
        request-id: request-id,
        matched-at: stacks-block-height,
        status: "active"
      }
    )
    
    (var-set next-support-id (+ match-id u1))
    (ok match-id)
  )
)

;; Rating System Functions
(define-public (rate-supporter (supporter principal) (rating uint) (feedback-hash (buff 32)))
  (let
    (
      (supporter-data (unwrap! (map-get? peer-supporters { supporter: supporter }) err-not-found))
    )
    (asserts! (and (>= rating u1) (<= rating u5)) err-invalid-rating)
    
    ;; Record rating
    (map-set support-ratings
      { requester: tx-sender, supporter: supporter }
      {
        rating: rating,
        feedback-hash: feedback-hash,
        rated-at: stacks-block-height
      }
    )
    
    ;; Update supporter's aggregate rating
    (map-set peer-supporters
      { supporter: supporter }
      (merge supporter-data {
        rating-sum: (+ (get rating-sum supporter-data) rating),
        rating-count: (+ (get rating-count supporter-data) u1)
      })
    )
    
    (ok true)
  )
)

;; Administrative Functions
(define-public (set-matching-fee (new-fee uint))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set matching-fee new-fee)
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-support-request (request-id uint))
  (map-get? support-requests { request-id: request-id })
)

(define-read-only (get-supporter-profile (supporter principal))
  (map-get? peer-supporters { supporter: supporter })
)

(define-read-only (get-supporter-rating (supporter principal))
  (match (map-get? peer-supporters { supporter: supporter })
    supporter-data (if (> (get rating-count supporter-data) u0)
                     (some (/ (get rating-sum supporter-data) (get rating-count supporter-data)))
                     none)
    none
  )
)

(define-read-only (get-match-details (match-id uint))
  (map-get? support-matches { match-id: match-id })
)

(define-read-only (get-matching-fee)
  (var-get matching-fee)
)