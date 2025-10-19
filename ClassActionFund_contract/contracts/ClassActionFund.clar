;; title: ClassActionFund
;; version: 1.0.0
;; summary: Multi-signature wallet for class action settlements
;; description: A multi-signature wallet contract requiring attorney and plaintiff approval for fund disbursements

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-authorized (err u101))
(define-constant err-already-approved (err u102))
(define-constant err-proposal-not-found (err u103))
(define-constant err-proposal-already-executed (err u104))
(define-constant err-insufficient-approvals (err u105))
(define-constant err-invalid-amount (err u106))
(define-constant err-transfer-failed (err u107))
(define-constant err-attorney-exists (err u108))
(define-constant err-plaintiff-exists (err u109))
(define-constant err-not-attorney (err u110))
(define-constant err-not-plaintiff (err u111))

;; data vars
(define-data-var proposal-counter uint u0)
(define-data-var attorney principal contract-owner)
(define-data-var plaintiff principal contract-owner)

;; data maps
(define-map proposals
    uint
    {
        recipient: principal,
        amount: uint,
        description: (string-ascii 256),
        attorney-approved: bool,
        plaintiff-approved: bool,
        executed: bool,
        created-at: uint
    }
)

(define-map approval-records
    {proposal-id: uint, approver: principal}
    bool
)

;; read only functions

(define-read-only (get-attorney)
    (var-get attorney)
)

(define-read-only (get-plaintiff)
    (var-get plaintiff)
)

(define-read-only (get-proposal (proposal-id uint))
    (map-get? proposals proposal-id)
)

(define-read-only (get-balance)
    (stx-get-balance (as-contract tx-sender))
)

(define-read-only (has-approved (proposal-id uint) (approver principal))
    (default-to false (map-get? approval-records {proposal-id: proposal-id, approver: approver}))
)

(define-read-only (get-proposal-count)
    (var-get proposal-counter)
)

(define-read-only (is-attorney (address principal))
    (is-eq address (var-get attorney))
)

(define-read-only (is-plaintiff (address principal))
    (is-eq address (var-get plaintiff))
)

;; public functions

(define-public (set-attorney (new-attorney principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set attorney new-attorney)
        (ok true)
    )
)

(define-public (set-plaintiff (new-plaintiff principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (var-set plaintiff new-plaintiff)
        (ok true)
    )
)

(define-public (deposit (amount uint))
    (begin
        (asserts! (> amount u0) err-invalid-amount)
        (stx-transfer? amount tx-sender (as-contract tx-sender))
    )
)

(define-public (create-proposal (recipient principal) (amount uint) (description (string-ascii 256)))
    (let
        (
            (proposal-id (+ (var-get proposal-counter) u1))
        )
        (asserts! (or (is-eq tx-sender (var-get attorney)) (is-eq tx-sender (var-get plaintiff))) err-not-authorized)
        (asserts! (> amount u0) err-invalid-amount)

        (map-set proposals proposal-id
            {
                recipient: recipient,
                amount: amount,
                description: description,
                attorney-approved: false,
                plaintiff-approved: false,
                executed: false,
                created-at: block-height
            }
        )

        (var-set proposal-counter proposal-id)
        (ok proposal-id)
    )
)

(define-public (approve-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
            (is-attorney-caller (is-eq tx-sender (var-get attorney)))
            (is-plaintiff-caller (is-eq tx-sender (var-get plaintiff)))
        )
        (asserts! (or is-attorney-caller is-plaintiff-caller) err-not-authorized)
        (asserts! (not (get executed proposal)) err-proposal-already-executed)
        (asserts! (not (has-approved proposal-id tx-sender)) err-already-approved)

        (map-set approval-records {proposal-id: proposal-id, approver: tx-sender} true)

        (map-set proposals proposal-id
            (merge proposal
                {
                    attorney-approved: (or (get attorney-approved proposal) is-attorney-caller),
                    plaintiff-approved: (or (get plaintiff-approved proposal) is-plaintiff-caller)
                }
            )
        )

        (ok true)
    )
)

(define-public (execute-proposal (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
        )
        (asserts! (or (is-eq tx-sender (var-get attorney)) (is-eq tx-sender (var-get plaintiff))) err-not-authorized)
        (asserts! (not (get executed proposal)) err-proposal-already-executed)
        (asserts! (and (get attorney-approved proposal) (get plaintiff-approved proposal)) err-insufficient-approvals)

        (map-set proposals proposal-id
            (merge proposal {executed: true})
        )

        (try! (as-contract (stx-transfer? (get amount proposal) tx-sender (get recipient proposal))))
        (ok true)
    )
)

(define-public (revoke-approval (proposal-id uint))
    (let
        (
            (proposal (unwrap! (map-get? proposals proposal-id) err-proposal-not-found))
            (is-attorney-caller (is-eq tx-sender (var-get attorney)))
            (is-plaintiff-caller (is-eq tx-sender (var-get plaintiff)))
        )
        (asserts! (or is-attorney-caller is-plaintiff-caller) err-not-authorized)
        (asserts! (not (get executed proposal)) err-proposal-already-executed)
        (asserts! (has-approved proposal-id tx-sender) err-not-authorized)

        (map-set approval-records {proposal-id: proposal-id, approver: tx-sender} false)

        (map-set proposals proposal-id
            (merge proposal
                {
                    attorney-approved: (if is-attorney-caller false (get attorney-approved proposal)),
                    plaintiff-approved: (if is-plaintiff-caller false (get plaintiff-approved proposal))
                }
            )
        )

        (ok true)
    )
)
