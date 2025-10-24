;; Property Management Platform
;; Handles rent collection, maintenance requests, lease management, and financial reporting

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-invalid-amount (err u103))
(define-constant err-already-paid (err u104))

;; Request status
(define-constant status-pending u1)
(define-constant status-in-progress u2)
(define-constant status-completed u3)

;; Data Variables
(define-data-var lease-counter uint u0)
(define-data-var payment-counter uint u0)
(define-data-var request-counter uint u0)

;; Data Maps
(define-map leases
  { lease-id: uint }
  {
    property-address: (string-ascii 100),
    tenant: principal,
    monthly-rent: uint,
    lease-start: uint,
    lease-end: uint,
    active: bool,
    landlord: principal
  }
)

(define-map rent-payments
  { payment-id: uint }
  {
    lease-id: uint,
    amount: uint,
    period: (string-ascii 20),
    paid-by: principal,
    paid-at: uint
  }
)

(define-map maintenance-requests
  { request-id: uint }
  {
    lease-id: uint,
    issue-description: (string-ascii 200),
    priority: uint,
    status: uint,
    requested-by: principal,
    requested-at: uint,
    resolved-at: uint
  }
)

(define-map financial-summary
  { landlord: principal, period: (string-ascii 20) }
  {
    total-collected: uint,
    outstanding-rent: uint,
    maintenance-costs: uint,
    active-leases: uint
  }
)

(define-map authorized-landlords
  { landlord: principal }
  { authorized: bool }
)

;; Private Functions
(define-private (is-landlord (user principal))
  (or
    (is-eq user contract-owner)
    (default-to false (get authorized (map-get? authorized-landlords { landlord: user })))
  )
)

;; Public Functions
(define-public (authorize-landlord (landlord principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-landlords { landlord: landlord } { authorized: true }))
  )
)

(define-public (create-lease
  (property-address (string-ascii 100))
  (tenant principal)
  (monthly-rent uint)
  (lease-start uint)
  (lease-end uint)
)
  (let
    (
      (lease-id (+ (var-get lease-counter) u1))
    )
    (asserts! (is-landlord tx-sender) err-unauthorized)
    (asserts! (> monthly-rent u0) err-invalid-amount)
    
    (map-set leases
      { lease-id: lease-id }
      {
        property-address: property-address,
        tenant: tenant,
        monthly-rent: monthly-rent,
        lease-start: lease-start,
        lease-end: lease-end,
        active: true,
        landlord: tx-sender
      }
    )
    
    (var-set lease-counter lease-id)
    (ok lease-id)
  )
)

(define-public (record-payment
  (lease-id uint)
  (amount uint)
  (period (string-ascii 20))
)
  (let
    (
      (payment-id (+ (var-get payment-counter) u1))
      (lease (unwrap! (map-get? leases { lease-id: lease-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get tenant lease)) err-unauthorized)
    (asserts! (> amount u0) err-invalid-amount)
    
    (map-set rent-payments
      { payment-id: payment-id }
      {
        lease-id: lease-id,
        amount: amount,
        period: period,
        paid-by: tx-sender,
        paid-at: stacks-block-height
      }
    )
    
    (var-set payment-counter payment-id)
    (ok payment-id)
  )
)

(define-public (submit-maintenance-request
  (lease-id uint)
  (issue-description (string-ascii 200))
  (priority uint)
)
  (let
    (
      (request-id (+ (var-get request-counter) u1))
      (lease (unwrap! (map-get? leases { lease-id: lease-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get tenant lease)) err-unauthorized)
    
    (map-set maintenance-requests
      { request-id: request-id }
      {
        lease-id: lease-id,
        issue-description: issue-description,
        priority: priority,
        status: status-pending,
        requested-by: tx-sender,
        requested-at: stacks-block-height,
        resolved-at: u0
      }
    )
    
    (var-set request-counter request-id)
    (ok request-id)
  )
)

(define-public (update-request-status (request-id uint) (new-status uint))
  (let
    (
      (request (unwrap! (map-get? maintenance-requests { request-id: request-id }) err-not-found))
      (lease (unwrap! (map-get? leases { lease-id: (get lease-id request) }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get landlord lease)) err-unauthorized)
    
    (ok (map-set maintenance-requests
      { request-id: request-id }
      (merge request {
        status: new-status,
        resolved-at: (if (is-eq new-status status-completed) stacks-block-height u0)
      })
    ))
  )
)

(define-public (update-financial-summary
  (period (string-ascii 20))
  (total-collected uint)
  (outstanding-rent uint)
  (maintenance-costs uint)
  (active-leases uint)
)
  (begin
    (asserts! (is-landlord tx-sender) err-unauthorized)
    
    (ok (map-set financial-summary
      { landlord: tx-sender, period: period }
      {
        total-collected: total-collected,
        outstanding-rent: outstanding-rent,
        maintenance-costs: maintenance-costs,
        active-leases: active-leases
      }
    ))
  )
)

;; Read-only Functions
(define-read-only (get-lease (lease-id uint))
  (ok (map-get? leases { lease-id: lease-id }))
)

(define-read-only (get-payment (payment-id uint))
  (ok (map-get? rent-payments { payment-id: payment-id }))
)

(define-read-only (get-maintenance-request (request-id uint))
  (ok (map-get? maintenance-requests { request-id: request-id }))
)

(define-read-only (get-financial-summary (landlord principal) (period (string-ascii 20)))
  (ok (map-get? financial-summary { landlord: landlord, period: period }))
)

(define-read-only (get-lease-count)
  (ok (var-get lease-counter))
)


;; title: property-manager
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

