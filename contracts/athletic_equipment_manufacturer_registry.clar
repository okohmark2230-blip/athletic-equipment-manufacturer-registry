;; title: athletic_equipment_manufacturer_registry
;; version: 1.0.0
;; summary: Smart contract for Athletic Equipment Manufacturer Registry

(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-FOUND u404)
(define-constant ERR-UNAUTHORIZED u403)
(define-constant ERR-ALREADY-EXISTS u409)
(define-constant ERR-INVALID-INPUT u400)

(define-map manufacturers { id: uint } { 
  name: (string-ascii 100),
  contact: (string-ascii 100),
  certifications: (string-ascii 200),
  registered-at: uint,
  is-active: bool,
  owner: principal
})

(define-map manufacturer-count { dummy: bool } { count: uint })

(define-map equipment-catalog { mfg-id: uint } {
  equipment-types: (string-ascii 300),
  last-updated: uint
})

(define-data-var total-registrations uint u0)

(define-read-only (get-manufacturer (id uint))
  (ok (map-get? manufacturers { id: id }))
)

(define-read-only (get-equipment-catalog (mfg-id uint))
  (ok (map-get? equipment-catalog { mfg-id: mfg-id }))
)

(define-read-only (get-total-registrations)
  (ok (var-get total-registrations))
)

(define-public (register-manufacturer 
  (id uint) 
  (name (string-ascii 100))
  (contact (string-ascii 100))
  (certifications (string-ascii 200)))
  (let ((current-count (var-get total-registrations)))
    (match (map-get? manufacturers { id: id })
      existing-mfg (err ERR-ALREADY-EXISTS)
      (begin
        (map-set manufacturers { id: id } {
          name: name,
          contact: contact,
          certifications: certifications,
          registered-at: burn-block-height,
          is-active: true,
          owner: tx-sender
        })
        (var-set total-registrations (+ current-count u1))
        (ok id)
      )
    )
  )
)

(define-public (update-equipment-catalog 
  (mfg-id uint)
  (equipment-types (string-ascii 300)))
  (match (map-get? manufacturers { id: mfg-id })
    manufacturer
    (if (is-eq (get owner manufacturer) tx-sender)
      (begin
        (map-set equipment-catalog { mfg-id: mfg-id } {
          equipment-types: equipment-types,
          last-updated: burn-block-height
        })
        (ok true)
      )
      (err ERR-UNAUTHORIZED)
    )
    (err ERR-NOT-FOUND)
  )
)

(define-public (deactivate-manufacturer (id uint))
  (match (map-get? manufacturers { id: id })
    manufacturer
    (if (is-eq (get owner manufacturer) tx-sender)
      (begin
        (map-set manufacturers { id: id } {
          name: (get name manufacturer),
          contact: (get contact manufacturer),
          certifications: (get certifications manufacturer),
          registered-at: (get registered-at manufacturer),
          is-active: false,
          owner: (get owner manufacturer)
        })
        (ok true)
      )
      (err ERR-UNAUTHORIZED)
    )
    (err ERR-NOT-FOUND)
  )
)

(define-public (renew-certification (id uint) (new-certifications (string-ascii 200)))
  (match (map-get? manufacturers { id: id })
    manufacturer
    (if (is-eq (get owner manufacturer) tx-sender)
      (begin
        (map-set manufacturers { id: id } {
          name: (get name manufacturer),
          contact: (get contact manufacturer),
          certifications: new-certifications,
          registered-at: (get registered-at manufacturer),
          is-active: (get is-active manufacturer),
          owner: (get owner manufacturer)
        })
        (ok true)
      )
      (err ERR-UNAUTHORIZED)
    )
    (err ERR-NOT-FOUND)
  )
)
