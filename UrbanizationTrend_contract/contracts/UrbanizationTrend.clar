
;; title: UrbanizationTrend
;; version: 1.0.0
;; summary: Synthetic assets tracking global urbanization and smart city development exposure
;; description: This contract manages synthetic assets that represent exposure to urbanization trends
;;              and smart city development globally. Users can mint, trade, and redeem these assets.

;; traits
;;

;; token definitions
(define-fungible-token urbanization-token)

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-insufficient-balance (err u101))
(define-constant err-invalid-amount (err u102))
(define-constant err-asset-not-found (err u103))
(define-constant err-unauthorized (err u104))

;; Urbanization metrics constants
(define-constant urbanization-base-price u1000000) ;; 1 STX in microSTX
(define-constant smart-city-base-price u1500000)   ;; 1.5 STX in microSTX

;; data vars
(define-data-var total-supply uint u0)
(define-data-var urbanization-index uint u100) ;; Base index of 100
(define-data-var smart-city-index uint u100)   ;; Base index of 100
(define-data-var last-update-block uint block-height)

;; data maps
(define-map asset-balances
    { asset-type: (string-ascii 20), owner: principal }
    { balance: uint }
)

(define-map urbanization-metrics
    { city: (string-ascii 50) }
    {
        population: uint,
        development-score: uint,
        last-updated: uint
    }
)

(define-map synthetic-positions
    { owner: principal, asset-id: uint }
    {
        asset-type: (string-ascii 20),
        amount: uint,
        entry-price: uint,
        timestamp: uint
    }
)

(define-map position-counter principal uint)

;; public functions

;; Initialize urbanization metrics for a city
(define-public (add-city-metrics (city (string-ascii 50)) (population uint) (development-score uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> population u0) err-invalid-amount)
        (asserts! (<= development-score u100) err-invalid-amount)
        (map-set urbanization-metrics
            { city: city }
            {
                population: population,
                development-score: development-score,
                last-updated: block-height
            }
        )
        (ok true)
    )
)

;; Update urbanization index based on global trends
(define-public (update-urbanization-index (new-index uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> new-index u0) err-invalid-amount)
        (var-set urbanization-index new-index)
        (var-set last-update-block block-height)
        (ok true)
    )
)

;; Update smart city development index
(define-public (update-smart-city-index (new-index uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (asserts! (> new-index u0) err-invalid-amount)
        (var-set smart-city-index new-index)
        (var-set last-update-block block-height)
        (ok true)
    )
)

;; Mint synthetic urbanization assets
(define-public (mint-urbanization-asset (amount uint))
    (let
        (
            (current-price (calculate-urbanization-price))
            (total-cost (* amount current-price))
            (position-id (+ (default-to u0 (map-get? position-counter tx-sender)) u1))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (try! (stx-transfer? total-cost tx-sender (as-contract tx-sender)))
        (try! (ft-mint? urbanization-token amount tx-sender))

        ;; Record the synthetic position
        (map-set synthetic-positions
            { owner: tx-sender, asset-id: position-id }
            {
                asset-type: "urbanization",
                amount: amount,
                entry-price: current-price,
                timestamp: block-height
            }
        )

        ;; Update position counter
        (map-set position-counter tx-sender position-id)

        ;; Update total supply
        (var-set total-supply (+ (var-get total-supply) amount))

        (ok position-id)
    )
)

;; Mint synthetic smart city assets
(define-public (mint-smart-city-asset (amount uint))
    (let
        (
            (current-price (calculate-smart-city-price))
            (total-cost (* amount current-price))
            (position-id (+ (default-to u0 (map-get? position-counter tx-sender)) u1))
        )
        (asserts! (> amount u0) err-invalid-amount)
        (try! (stx-transfer? total-cost tx-sender (as-contract tx-sender)))
        (try! (ft-mint? urbanization-token amount tx-sender))

        ;; Record the synthetic position
        (map-set synthetic-positions
            { owner: tx-sender, asset-id: position-id }
            {
                asset-type: "smart-city",
                amount: amount,
                entry-price: current-price,
                timestamp: block-height
            }
        )

        ;; Update position counter
        (map-set position-counter tx-sender position-id)

        ;; Update total supply
        (var-set total-supply (+ (var-get total-supply) amount))

        (ok position-id)
    )
)

;; Redeem synthetic assets
(define-public (redeem-asset (asset-id uint))
    (let
        (
            (position (unwrap! (map-get? synthetic-positions { owner: tx-sender, asset-id: asset-id }) err-asset-not-found))
            (asset-type (get asset-type position))
            (amount (get amount position))
            (current-price (if (is-eq asset-type "urbanization")
                              (calculate-urbanization-price)
                              (calculate-smart-city-price)))
            (redemption-value (* amount current-price))
        )
        ;; Burn the tokens
        (try! (ft-burn? urbanization-token amount tx-sender))

        ;; Transfer STX back to user
        (try! (as-contract (stx-transfer? redemption-value tx-sender tx-sender)))

        ;; Remove the position
        (map-delete synthetic-positions { owner: tx-sender, asset-id: asset-id })

        ;; Update total supply
        (var-set total-supply (- (var-get total-supply) amount))

        (ok redemption-value)
    )
)

;; Transfer synthetic assets between users
(define-public (transfer-asset (amount uint) (recipient principal))
    (begin
        (asserts! (> amount u0) err-invalid-amount)
        (try! (ft-transfer? urbanization-token amount tx-sender recipient))
        (ok true)
    )
)

;; read only functions

;; Get current urbanization asset price
(define-read-only (calculate-urbanization-price)
    (/ (* urbanization-base-price (var-get urbanization-index)) u100)
)

;; Get current smart city asset price
(define-read-only (calculate-smart-city-price)
    (/ (* smart-city-base-price (var-get smart-city-index)) u100)
)

;; Get user's token balance
(define-read-only (get-balance (user principal))
    (ok (ft-get-balance urbanization-token user))
)

;; Get total token supply
(define-read-only (get-total-supply)
    (ok (var-get total-supply))
)

;; Get current urbanization index
(define-read-only (get-urbanization-index)
    (ok (var-get urbanization-index))
)

;; Get current smart city index
(define-read-only (get-smart-city-index)
    (ok (var-get smart-city-index))
)

;; Get city metrics
(define-read-only (get-city-metrics (city (string-ascii 50)))
    (map-get? urbanization-metrics { city: city })
)

;; Get synthetic position details
(define-read-only (get-position (owner principal) (asset-id uint))
    (map-get? synthetic-positions { owner: owner, asset-id: asset-id })
)

;; Get user's position count
(define-read-only (get-position-count (user principal))
    (default-to u0 (map-get? position-counter user))
)

;; Calculate potential profit/loss for a position
(define-read-only (calculate-pnl (owner principal) (asset-id uint))
    (match (map-get? synthetic-positions { owner: owner, asset-id: asset-id })
        position
        (let
            (
                (asset-type (get asset-type position))
                (amount (get amount position))
                (entry-price (get entry-price position))
                (current-price (if (is-eq asset-type "urbanization")
                                  (calculate-urbanization-price)
                                  (calculate-smart-city-price)))
                (entry-value (* amount entry-price))
                (current-value (* amount current-price))
            )
            (ok (- current-value entry-value))
        )
        err-asset-not-found
    )
)

;; Get last update block
(define-read-only (get-last-update)
    (ok (var-get last-update-block))
)

;; private functions

;; Helper function to validate asset type
(define-private (is-valid-asset-type (asset-type (string-ascii 20)))
    (or (is-eq asset-type "urbanization") (is-eq asset-type "smart-city"))
)
