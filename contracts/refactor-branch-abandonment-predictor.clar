;; Refactor Branch Abandonment Predictor
;; Calculates probability that your 'feat/modernize-codebase' branch will merge

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-unauthorized (err u100))
(define-constant err-not-found (err u101))
(define-constant err-invalid-input (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-calculation-error (err u104))

;; Branch status constants
(define-constant status-active u0)
(define-constant status-stale u1)
(define-constant status-abandoned u2)
(define-constant status-merged u3)
(define-constant status-closed u4)

;; Abandonment thresholds (in blocks, roughly equivalent to days)
(define-constant threshold-fresh u30)
(define-constant threshold-concerning u90)
(define-constant threshold-critical u180)
(define-constant threshold-abandoned u365)

;; Data Variables
(define-data-var total-branches uint u0)
(define-data-var total-merged uint u0)
(define-data-var total-abandoned uint u0)
(define-data-var longest-branch-age uint u0)

;; Data Maps
(define-map refactor-branches
  uint
  {
    branch-name: (string-ascii 100),
    description: (string-ascii 300),
    creator: principal,
    created-at-block: uint,
    last-commit-block: uint,
    commit-count: uint,
    status: uint,
    ambition-level: uint,
    lines-changed: uint
  }
)

(define-map developer-track-record
  principal
  {
    branches-created: uint,
    branches-merged: uint,
    branches-abandoned: uint,
    total-commits: uint,
    reliability-score: uint
  }
)

(define-map branch-activity-log
  { branch-id: uint, log-index: uint }
  {
    activity-type: (string-ascii 50),
    block-height: uint,
    description: (string-ascii 200)
  }
)

(define-map branch-log-counter
  uint
  uint
)

;; Read-Only Functions

(define-read-only (get-branch-info (branch-id uint))
  (ok (map-get? refactor-branches branch-id))
)

(define-read-only (get-developer-stats (developer principal))
  (ok (map-get? developer-track-record developer))
)

(define-read-only (get-total-branches)
  (ok (var-get total-branches))
)

(define-read-only (get-success-rate)
  (let
    (
      (total (var-get total-branches))
      (merged (var-get total-merged))
    )
    (ok 
      (if (> total u0)
        (/ (* merged u100) total)
        u0
      )
    )
  )
)

(define-read-only (calculate-abandonment-probability (branch-id uint))
  (match (map-get? refactor-branches branch-id)
    branch-data
      (let
        (
          (blocks-since-commit (- stacks-block-height (get last-commit-block branch-data)))
          (branch-age (- stacks-block-height (get created-at-block branch-data)))
          (ambition (get ambition-level branch-data))
          (commits (get commit-count branch-data))
        )
        (ok
          ;; Complex probability calculation
          (if (is-eq (get status branch-data) status-merged)
            u0  ;; Already merged, 0% abandonment
            (if (is-eq (get status branch-data) status-abandoned)
              u100  ;; Already abandoned, 100% probability
              ;; Calculate based on multiple factors
              (let
                (
                  (inactivity-score (if (>= blocks-since-commit threshold-abandoned) u40
                    (if (>= blocks-since-commit threshold-critical) u30
                      (if (>= blocks-since-commit threshold-concerning) u20 u10))))
                  (ambition-penalty (* ambition u5))
                  (commit-bonus (if (> commits u10) u10 (if (> commits u5) u5 u0)))
                  (age-penalty (if (> branch-age threshold-abandoned) u20
                    (if (> branch-age threshold-critical) u10 u5)))
                )
                (let
                  ((raw-probability (+ inactivity-score ambition-penalty age-penalty)))
                  (if (> raw-probability commit-bonus)
                    (- raw-probability commit-bonus)
                    u0
                  )
                )
              )
            )
          )
        )
      )
    err-not-found
  )
)

(define-read-only (estimate-time-to-merge (branch-id uint))
  (match (map-get? refactor-branches branch-id)
    branch-data
      (let
        (
          (commits (get commit-count branch-data))
          (ambition (get ambition-level branch-data))
          (branch-age (- stacks-block-height (get created-at-block branch-data)))
        )
        (ok
          ;; Estimate in blocks (roughly days)
          (if (< commits u5)
            (* ambition u30)  ;; Low progress, will take a while
            (if (< commits u20)
              (* ambition u15)  ;; Decent progress
              (* ambition u5)   ;; Good progress, might actually finish
            )
          )
        )
      )
    err-not-found
  )
)

;; Public Functions

(define-public (register-branch
  (branch-name (string-ascii 100))
  (description (string-ascii 300))
  (ambition-level uint)
  (initial-lines-changed uint))
  (let
    (
      (branch-id (+ (var-get total-branches) u1))
      (current-block stacks-block-height)
    )
    ;; Validate inputs
    (asserts! (> (len branch-name) u0) err-invalid-input)
    (asserts! (and (>= ambition-level u1) (<= ambition-level u10)) err-invalid-input)
    
    ;; Store branch info
    (map-set refactor-branches branch-id
      {
        branch-name: branch-name,
        description: description,
        creator: tx-sender,
        created-at-block: current-block,
        last-commit-block: current-block,
        commit-count: u1,
        status: status-active,
        ambition-level: ambition-level,
        lines-changed: initial-lines-changed
      }
    )
    
    ;; Initialize activity log
    (map-set branch-log-counter branch-id u1)
    (map-set branch-activity-log { branch-id: branch-id, log-index: u1 }
      {
        activity-type: "branch-created",
        block-height: current-block,
        description: "Initial branch creation"
      }
    )
    
    ;; Update developer stats
    (match (map-get? developer-track-record tx-sender)
      existing-stats
        (map-set developer-track-record tx-sender
          {
            branches-created: (+ (get branches-created existing-stats) u1),
            branches-merged: (get branches-merged existing-stats),
            branches-abandoned: (get branches-abandoned existing-stats),
            total-commits: (+ (get total-commits existing-stats) u1),
            reliability-score: (get reliability-score existing-stats)
          }
        )
        (map-set developer-track-record tx-sender
          {
            branches-created: u1,
            branches-merged: u0,
            branches-abandoned: u0,
            total-commits: u1,
            reliability-score: u50
          }
        )
    )
    
    ;; Update global counter
    (var-set total-branches branch-id)
    
    (ok branch-id)
  )
)

(define-public (log-commit (branch-id uint) (lines-added uint))
  (match (map-get? refactor-branches branch-id)
    branch-data
      (let
        (
          (current-block stacks-block-height)
          (log-count (default-to u0 (map-get? branch-log-counter branch-id)))
          (new-log-index (+ log-count u1))
        )
        ;; Verify branch is not closed
        (asserts! (or (is-eq (get status branch-data) status-active)
                     (is-eq (get status branch-data) status-stale)) err-invalid-input)
        
        ;; Update branch info
        (map-set refactor-branches branch-id
          (merge branch-data {
            last-commit-block: current-block,
            commit-count: (+ (get commit-count branch-data) u1),
            lines-changed: (+ (get lines-changed branch-data) lines-added),
            status: status-active
          })
        )
        
        ;; Log activity
        (map-set branch-activity-log { branch-id: branch-id, log-index: new-log-index }
          {
            activity-type: "commit",
            block-height: current-block,
            description: "New commit pushed"
          }
        )
        (map-set branch-log-counter branch-id new-log-index)
        
        ;; Update developer stats
        (match (map-get? developer-track-record tx-sender)
          dev-stats
            (map-set developer-track-record tx-sender
              (merge dev-stats { total-commits: (+ (get total-commits dev-stats) u1) })
            )
          true
        )
        
        (ok true)
      )
    err-not-found
  )
)

(define-public (mark-branch-merged (branch-id uint))
  (match (map-get? refactor-branches branch-id)
    branch-data
      (begin
        (asserts! (is-eq tx-sender (get creator branch-data)) err-unauthorized)
        
        ;; Update branch status
        (map-set refactor-branches branch-id
          (merge branch-data { status: status-merged })
        )
        
        ;; Update developer stats
        (match (map-get? developer-track-record tx-sender)
          dev-stats
            (let
              (
                (new-merged (+ (get branches-merged dev-stats) u1))
                (created (get branches-created dev-stats))
                (new-reliability (if (> created u0) (/ (* new-merged u100) created) u50))
              )
              (map-set developer-track-record tx-sender
                (merge dev-stats { 
                  branches-merged: new-merged,
                  reliability-score: new-reliability
                })
              )
            )
          true
        )
        
        ;; Update global stats
        (var-set total-merged (+ (var-get total-merged) u1))
        
        (ok true)
      )
    err-not-found
  )
)

(define-public (mark-branch-abandoned (branch-id uint))
  (match (map-get? refactor-branches branch-id)
    branch-data
      (begin
        (asserts! (is-eq tx-sender (get creator branch-data)) err-unauthorized)
        
        ;; Update branch status
        (map-set refactor-branches branch-id
          (merge branch-data { status: status-abandoned })
        )
        
        ;; Update developer stats
        (match (map-get? developer-track-record tx-sender)
          dev-stats
            (let
              (
                (new-abandoned (+ (get branches-abandoned dev-stats) u1))
                (created (get branches-created dev-stats))
                (merged (get branches-merged dev-stats))
                (new-reliability (if (> created u0) (/ (* merged u100) created) u50))
              )
              (map-set developer-track-record tx-sender
                (merge dev-stats { 
                  branches-abandoned: new-abandoned,
                  reliability-score: new-reliability
                })
              )
            )
          true
        )
        
        ;; Update global stats
        (var-set total-abandoned (+ (var-get total-abandoned) u1))
        
        (ok true)
      )
    err-not-found
  )
)

(define-read-only (get-branch-health (branch-id uint))
  (match (map-get? refactor-branches branch-id)
    branch-data
      (let
        (
          (blocks-inactive (- stacks-block-height (get last-commit-block branch-data)))
          (commit-count (get commit-count branch-data))
        )
        (ok {
          health-score: (if (< blocks-inactive threshold-fresh) u100
            (if (< blocks-inactive threshold-concerning) u75
              (if (< blocks-inactive threshold-critical) u50
                (if (< blocks-inactive threshold-abandoned) u25 u0)))),
          commits: commit-count,
          days-inactive: blocks-inactive,
          status: (get status branch-data)
        })
      )
    err-not-found
  )
)

;; title: refactor-branch-abandonment-predictor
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

