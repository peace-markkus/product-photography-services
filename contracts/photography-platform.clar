(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-status (err u104))

(define-data-var project-nonce uint u0)

(define-map projects
  { project-id: uint }
  {
    studio: principal,
    client: principal,
    shoot-date: uint,
    delivery-date: uint,
    image-count: uint,
    status: (string-ascii 20),
    amount: uint,
    catalog-hash: (optional (string-ascii 64))
  }
)

(define-map project-images
  { project-id: uint, image-index: uint }
  {
    image-hash: (string-ascii 64),
    edited: bool,
    approved: bool
  }
)

(define-public (create-project (client principal) (shoot-date uint) (delivery-date uint) (image-count uint) (amount uint))
  (let
    (
      (project-id (+ (var-get project-nonce) u1))
    )
    (asserts! (> image-count u0) err-invalid-status)
    (map-set projects
      { project-id: project-id }
      {
        studio: tx-sender,
        client: client,
        shoot-date: shoot-date,
        delivery-date: delivery-date,
        image-count: image-count,
        status: "pending",
        amount: amount,
        catalog-hash: none
      }
    )
    (var-set project-nonce project-id)
    (ok project-id)
  )
)

(define-public (upload-image (project-id uint) (image-index uint) (image-hash (string-ascii 64)))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get studio project)) err-unauthorized)
    (asserts! (< image-index (get image-count project)) err-invalid-status)
    (map-set project-images
      { project-id: project-id, image-index: image-index }
      {
        image-hash: image-hash,
        edited: false,
        approved: false
      }
    )
    (ok true)
  )
)

(define-public (mark-edited (project-id uint) (image-index uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (image (unwrap! (map-get? project-images { project-id: project-id, image-index: image-index }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get studio project)) err-unauthorized)
    (map-set project-images
      { project-id: project-id, image-index: image-index }
      (merge image { edited: true })
    )
    (ok true)
  )
)

(define-public (approve-image (project-id uint) (image-index uint))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
      (image (unwrap! (map-get? project-images { project-id: project-id, image-index: image-index }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get client project)) err-unauthorized)
    (map-set project-images
      { project-id: project-id, image-index: image-index }
      (merge image { approved: true })
    )
    (ok true)
  )
)

(define-public (finalize-catalog (project-id uint) (catalog-hash (string-ascii 64)))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get studio project)) err-unauthorized)
    (map-set projects
      { project-id: project-id }
      (merge project { catalog-hash: (some catalog-hash), status: "completed" })
    )
    (ok true)
  )
)

(define-public (update-status (project-id uint) (new-status (string-ascii 20)))
  (let
    (
      (project (unwrap! (map-get? projects { project-id: project-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get studio project)) err-unauthorized)
    (map-set projects
      { project-id: project-id }
      (merge project { status: new-status })
    )
    (ok true)
  )
)

(define-read-only (get-project (project-id uint))
  (ok (map-get? projects { project-id: project-id }))
)

(define-read-only (get-image (project-id uint) (image-index uint))
  (ok (map-get? project-images { project-id: project-id, image-index: image-index }))
)

(define-read-only (get-project-count)
  (ok (var-get project-nonce))
)
