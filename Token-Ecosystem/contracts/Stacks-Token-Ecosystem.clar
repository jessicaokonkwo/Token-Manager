;; Decentralized Token Ecosystem Contract
;; Comprehensive decentralized token management platform

;; SYSTEM ERROR DEFINITIONS (numeric codes)
(define-constant ERR-PERMISSION-DENIED-ADMIN-REQUIRED u200)
(define-constant ERR-ENTITY-DOES-NOT-EXIST u201)
(define-constant ERR-DUPLICATE-ENTITY-CREATION-ATTEMPT u202)
(define-constant ERR-WALLET-BALANCE-INSUFFICIENT-FUNDS u203)
(define-constant ERR-TRANSACTION-AMOUNT-MUST-BE-POSITIVE u204)
(define-constant ERR-ECOSYSTEM-CURRENTLY-SUSPENDED u205)
(define-constant ERR-CIRCULAR-TRANSACTION-TO-SELF-PROHIBITED u206)
(define-constant ERR-SELF-DELEGATION-NOT-PERMITTED u207)
(define-constant ERR-TEXTUAL-INPUT-CANNOT-BE-EMPTY u208)
(define-constant ERR-STRING-LENGTH-EXCEEDS-MAXIMUM-LIMIT u209)
(define-constant ERR-DELEGATION-QUOTA-EXCEEDED-LIMIT u210)
(define-constant ERR-INVALID-PRINCIPAL-ADDRESS u211)

;; ECOSYSTEM CONFIGURATION CONSTANTS
(define-constant profile-display-name-minimum-characters u1)
(define-constant profile-display-name-maximum-characters u50)
(define-constant wallet-initial-token-balance u0)
(define-constant maximum-single-transaction-amount u1000000000)
(define-constant delegation-default-spending-limit u0)

;; PLATFORM STATE MANAGEMENT VARIABLES
(define-data-var ecosystem-supreme-administrator principal tx-sender)
(define-data-var ecosystem-platform-identifier (string-ascii 50) "DecentralizedTokenEcosystem")
(define-data-var total-tokens-in-active-circulation uint u0)
(define-data-var ecosystem-operational-availability-status bool true)
(define-data-var platform-version-number uint u1)
(define-data-var total-registered-user-accounts uint u0)

;; COMPREHENSIVE DATA STORAGE ARCHITECTURE
(define-map ecosystem-participant-token-holdings
  principal
  uint
)

(define-map third-party-spending-delegation-permissions
  {delegating-token-owner: principal, authorized-spending-delegate: principal}
  {approved-spending-quota: uint, delegation-creation-timestamp: uint}
)

(define-map ecosystem-member-identity-profiles
  principal
  {
    public-display-identifier: (string-ascii 50),
    account-creation-block-height: uint,
    profile-last-updated-timestamp: uint,
    account-activity-status: bool
  }
)

(define-map administrative-action-audit-log
  uint
  {
    action-performing-administrator: principal,
    administrative-operation-type: (string-ascii 30),
    operation-execution-block-height: uint,
    affected-target-address: (optional principal)
  }
)

;; CORE VALIDATION AND UTILITY INFRASTRUCTURE
(define-private (validate-ecosystem-administrator-privileges (requesting-account principal))
  (if (is-eq requesting-account (var-get ecosystem-supreme-administrator))
      (ok true)
      (err ERR-PERMISSION-DENIED-ADMIN-REQUIRED)
  )
)

(define-private (validate-principal-address (address principal))
  (if (is-standard address)
      (ok true)
      (err ERR-INVALID-PRINCIPAL-ADDRESS)
  )
)

(define-private (retrieve-participant-balance-with-fallback (participant-wallet-address principal))
  (default-to wallet-initial-token-balance (map-get? ecosystem-participant-token-holdings participant-wallet-address))
)

(define-private (enforce-ecosystem-operational-requirements)
  (if (var-get ecosystem-operational-availability-status)
      (ok true)
      (err ERR-ECOSYSTEM-CURRENTLY-SUSPENDED)
  )
)

(define-private (validate-transaction-amount-requirements (proposed-transaction-amount uint))
  (if (and (> proposed-transaction-amount u0) (<= proposed-transaction-amount maximum-single-transaction-amount))
      (ok true)
      (err ERR-TRANSACTION-AMOUNT-MUST-BE-POSITIVE)
  )
)

(define-private (verify-sufficient-account-balance (account principal) (requested-transaction-amount uint))
  (let ((balance (retrieve-participant-balance-with-fallback account)))
    (if (>= balance requested-transaction-amount)
        (ok true)
        (err ERR-WALLET-BALANCE-INSUFFICIENT-FUNDS)
    )
  )
)

(define-private (validate-textual-input-requirements (provided-text-input (string-ascii 50)))
  (let ((len-input (len provided-text-input)))
    (if (and (> len-input u0) (<= len-input profile-display-name-maximum-characters))
        (ok true)
        (if (<= len-input u0)
            (err ERR-TEXTUAL-INPUT-CANNOT-BE-EMPTY)
            (err ERR-STRING-LENGTH-EXCEEDS-MAXIMUM-LIMIT)
        )
    )
  )
)

;; Enhanced string validation - returns validated string directly
(define-private (validate-string-input (input-string (string-ascii 50)))
  (let ((string-length (len input-string)))
    ;; Validate all requirements inline
    (asserts! (> string-length u0) (err ERR-TEXTUAL-INPUT-CANNOT-BE-EMPTY))
    (asserts! (<= string-length profile-display-name-maximum-characters) (err ERR-STRING-LENGTH-EXCEEDS-MAXIMUM-LIMIT))
    (asserts! (>= string-length profile-display-name-minimum-characters) (err ERR-TEXTUAL-INPUT-CANNOT-BE-EMPTY))
    ;; Return the validated string
    (ok input-string)
  )
)

(define-private (log-administrative-operation (operation-type (string-ascii 30)) (target-address (optional principal)))
  (let ((current-log-index (var-get platform-version-number)))
    (map-set administrative-action-audit-log current-log-index {
      action-performing-administrator: tx-sender,
      administrative-operation-type: operation-type,
      operation-execution-block-height: stacks-block-height,
      affected-target-address: target-address
    })
    (var-set platform-version-number (+ current-log-index u1))
    (ok true)
  )
)

;; ADVANCED TOKEN TRANSFER EXECUTION ENGINE
(define-private (execute-comprehensive-token-transfer
    (originating-sender-address principal)
    (destination-recipient-address principal)
    (transfer-token-quantity uint))
  (begin
    ;; Validate inputs first
    (try! (validate-principal-address originating-sender-address))
    (try! (validate-principal-address destination-recipient-address))
    (try! (validate-transaction-amount-requirements transfer-token-quantity))
    
    (let ((sender-current-token-balance (retrieve-participant-balance-with-fallback originating-sender-address))
          (recipient-current-token-balance (retrieve-participant-balance-with-fallback destination-recipient-address)))
      (try! (verify-sufficient-account-balance originating-sender-address transfer-token-quantity))

      (let ((calculated-sender-new-balance (- sender-current-token-balance transfer-token-quantity))
            (calculated-recipient-new-balance (+ recipient-current-token-balance transfer-token-quantity)))
        (map-set ecosystem-participant-token-holdings originating-sender-address calculated-sender-new-balance)
        (map-set ecosystem-participant-token-holdings destination-recipient-address calculated-recipient-new-balance)
        (ok {
          transfer-amount: transfer-token-quantity,
          sender-new-balance: calculated-sender-new-balance,
          recipient-new-balance: calculated-recipient-new-balance
        })
      )
    )
  )
)

;; COMPREHENSIVE ECOSYSTEM QUERY INTERFACE
(define-read-only (retrieve-comprehensive-ecosystem-statistics)
  {
    platform-identifier: (var-get ecosystem-platform-identifier),
    supreme-administrator: (var-get ecosystem-supreme-administrator),
    circulating-token-supply: (var-get total-tokens-in-active-circulation),
    operational-status: (var-get ecosystem-operational-availability-status),
    platform-version: (var-get platform-version-number),
    total-registered-users: (var-get total-registered-user-accounts),
    current-block-height: stacks-block-height,
    maximum-transaction-limit: maximum-single-transaction-amount
  }
)

(define-read-only (query-participant-token-balance (participant-wallet-address principal))
  (ok {
    wallet-address: participant-wallet-address,
    current-token-balance: (retrieve-participant-balance-with-fallback participant-wallet-address),
    balance-last-updated: stacks-block-height
  })
)

(define-read-only (examine-delegation-spending-privileges (token-owner-address principal) (delegate-spender-address principal))
  (let ((delegation-record (map-get? third-party-spending-delegation-permissions
                         {delegating-token-owner: token-owner-address, authorized-spending-delegate: delegate-spender-address})))
    (ok (match delegation-record
          delegation-info {
            owner: token-owner-address,
            delegate: delegate-spender-address,
            approved-quota: (get approved-spending-quota delegation-info),
            delegation-timestamp: (get delegation-creation-timestamp delegation-info),
            delegation-active: true
          }
          {
            owner: token-owner-address,
            delegate: delegate-spender-address,
            approved-quota: delegation-default-spending-limit,
            delegation-timestamp: u0,
            delegation-active: false
          }
    ))
  )
)

(define-read-only (retrieve-member-identity-profile (member-wallet-address principal))
  (map-get? ecosystem-member-identity-profiles member-wallet-address)
)

(define-read-only (check-ecosystem-operational-readiness)
  {
    operational-status: (var-get ecosystem-operational-availability-status),
    status-check-timestamp: stacks-block-height,
    administrator: (var-get ecosystem-supreme-administrator)
  }
)

;; TOKEN SUPPLY LIFECYCLE MANAGEMENT OPERATIONS
(define-public (mint-tokens-to-participant (recipient-wallet-address principal) (minting-token-quantity uint))
  (begin
    ;; Comprehensive input validation
    (try! (validate-ecosystem-administrator-privileges tx-sender))
    (try! (enforce-ecosystem-operational-requirements))
    (try! (validate-principal-address recipient-wallet-address))
    (try! (validate-transaction-amount-requirements minting-token-quantity))

    (let ((recipient-current-balance (retrieve-participant-balance-with-fallback recipient-wallet-address))
          (updated-ecosystem-token-supply (+ (var-get total-tokens-in-active-circulation) minting-token-quantity))
          (recipient-updated-balance (+ recipient-current-balance minting-token-quantity)))
      
      ;; Validate calculated values before using them
      (asserts! (> recipient-updated-balance recipient-current-balance) (err ERR-TRANSACTION-AMOUNT-MUST-BE-POSITIVE))
      (asserts! (> updated-ecosystem-token-supply (var-get total-tokens-in-active-circulation)) (err ERR-TRANSACTION-AMOUNT-MUST-BE-POSITIVE))
      
      (map-set ecosystem-participant-token-holdings recipient-wallet-address recipient-updated-balance)
      (var-set total-tokens-in-active-circulation updated-ecosystem-token-supply)

      (print {
        ecosystem-operation: "advanced-token-minting",
        minting-recipient: recipient-wallet-address,
        minted-quantity: minting-token-quantity,
        recipient-new-balance: recipient-updated-balance,
        ecosystem-new-supply: updated-ecosystem-token-supply,
        minting-administrator: tx-sender,
        minting-block-height: stacks-block-height
      })

      (ok {
        minted-amount: minting-token-quantity,
        recipient-new-balance: recipient-updated-balance,
        total-supply: updated-ecosystem-token-supply
      })
    )
  )
)

(define-public (burn-participant-tokens (burning-token-quantity uint))
  (begin
    (try! (enforce-ecosystem-operational-requirements))
    (try! (validate-transaction-amount-requirements burning-token-quantity))
    (try! (verify-sufficient-account-balance tx-sender burning-token-quantity))

    (let ((participant-current-balance (retrieve-participant-balance-with-fallback tx-sender)))
      (asserts! (>= (var-get total-tokens-in-active-circulation) burning-token-quantity)
                (err ERR-WALLET-BALANCE-INSUFFICIENT-FUNDS))

      (let ((updated-ecosystem-supply (- (var-get total-tokens-in-active-circulation) burning-token-quantity))
            (participant-updated-balance (- participant-current-balance burning-token-quantity)))
        (map-set ecosystem-participant-token-holdings tx-sender participant-updated-balance)
        (var-set total-tokens-in-active-circulation updated-ecosystem-supply)

        (print {
          ecosystem-operation: "participant-token-burning",
          burning-participant: tx-sender,
          burned-quantity: burning-token-quantity,
          participant-remaining-balance: participant-updated-balance,
          ecosystem-reduced-supply: updated-ecosystem-supply,
          burn-execution-block: stacks-block-height
        })

        (ok {
          burned-amount: burning-token-quantity,
          remaining-balance: participant-updated-balance,
          new-total-supply: updated-ecosystem-supply
        })
      )
    )
  )
)

;; SOPHISTICATED TOKEN TRANSFER OPERATIONS
(define-public (initiate-direct-token-transfer (recipient-wallet-address principal) (transfer-token-amount uint))
  (begin
    ;; Comprehensive input validation - validate inputs immediately
    (try! (enforce-ecosystem-operational-requirements))
    (try! (validate-principal-address recipient-wallet-address))
    ;; Validate the amount before using it anywhere
    (asserts! (and (> transfer-token-amount u0) (<= transfer-token-amount maximum-single-transaction-amount))
              (err ERR-TRANSACTION-AMOUNT-MUST-BE-POSITIVE))
    (asserts! (not (is-eq tx-sender recipient-wallet-address))
              (err ERR-CIRCULAR-TRANSACTION-TO-SELF-PROHIBITED))

    ;; Use validated amount in transfer execution
    (let ((transfer-result (try! (execute-comprehensive-token-transfer tx-sender recipient-wallet-address transfer-token-amount))))
      (print {
        ecosystem-operation: "direct-peer-transfer",
        transfer-originator: tx-sender,
        transfer-destination: recipient-wallet-address,
        transferred-amount: transfer-token-amount,
        sender-new-balance: (get sender-new-balance transfer-result),
        recipient-new-balance: (get recipient-new-balance transfer-result),
        transfer-execution-block: stacks-block-height
      })

      (ok transfer-result)
    )
  )
)

;; DELEGATION PERMISSION MANAGEMENT SYSTEM
(define-public (establish-spending-delegation-authorization (authorized-delegate-address principal) (delegation-spending-quota uint))
  (begin
    (try! (enforce-ecosystem-operational-requirements))
    (try! (validate-principal-address authorized-delegate-address))
    (asserts! (not (is-eq tx-sender authorized-delegate-address))
              (err ERR-SELF-DELEGATION-NOT-PERMITTED))
    ;; Validate the quota before using it
    (asserts! (and (>= delegation-spending-quota u0) (<= delegation-spending-quota maximum-single-transaction-amount))
              (err ERR-TRANSACTION-AMOUNT-MUST-BE-POSITIVE))

    ;; Use validated quota in map storage
    (map-set third-party-spending-delegation-permissions
             {delegating-token-owner: tx-sender, authorized-spending-delegate: authorized-delegate-address}
             {approved-spending-quota: delegation-spending-quota,
              delegation-creation-timestamp: stacks-block-height})

    (print {
      ecosystem-operation: "spending-delegation-establishment",
      delegating-owner: tx-sender,
      authorized-delegate: authorized-delegate-address,
      approved-quota: delegation-spending-quota,
      delegation-timestamp: stacks-block-height
    })

    (ok {
      delegation-owner: tx-sender,
      authorized-delegate: authorized-delegate-address,
      approved-quota: delegation-spending-quota
    })
  )
)

;; COMPREHENSIVE MEMBER IDENTITY MANAGEMENT
(define-public (establish-member-identity-profile (public-display-name (string-ascii 50)))
  (let ((existing-profile-verification (retrieve-member-identity-profile tx-sender))
        (current-registered-users (var-get total-registered-user-accounts)))
    (try! (enforce-ecosystem-operational-requirements))
    (asserts! (is-none existing-profile-verification) (err ERR-DUPLICATE-ENTITY-CREATION-ATTEMPT))
    
    ;; Validate the string input directly and inline
    (asserts! (> (len public-display-name) u0) (err ERR-TEXTUAL-INPUT-CANNOT-BE-EMPTY))
    (asserts! (<= (len public-display-name) profile-display-name-maximum-characters) (err ERR-STRING-LENGTH-EXCEEDS-MAXIMUM-LIMIT))
    (asserts! (>= (len public-display-name) profile-display-name-minimum-characters) (err ERR-TEXTUAL-INPUT-CANNOT-BE-EMPTY))
    
    ;; Now use the validated input directly
    (map-set ecosystem-member-identity-profiles tx-sender {
      public-display-identifier: public-display-name,
      account-creation-block-height: stacks-block-height,
      profile-last-updated-timestamp: stacks-block-height,
      account-activity-status: true
    })

    (var-set total-registered-user-accounts (+ current-registered-users u1))

    (print {
      ecosystem-operation: "member-identity-profile-establishment",
      new-member-address: tx-sender,
      public-display-name: public-display-name,
      registration-block-height: stacks-block-height,
      total-ecosystem-members: (+ current-registered-users u1)
    })

    (ok {
      member-address: tx-sender,
      display-name: public-display-name,
      registration-block: stacks-block-height,
      profile-active: true
    })
  )
)

;; SUPREME ADMINISTRATIVE GOVERNANCE OPERATIONS
(define-public (modify-ecosystem-platform-identifier (updated-platform-name (string-ascii 50)))
  (begin
    (try! (validate-ecosystem-administrator-privileges tx-sender))
    
    ;; Validate the string input directly and inline
    (asserts! (> (len updated-platform-name) u0) (err ERR-TEXTUAL-INPUT-CANNOT-BE-EMPTY))
    (asserts! (<= (len updated-platform-name) profile-display-name-maximum-characters) (err ERR-STRING-LENGTH-EXCEEDS-MAXIMUM-LIMIT))
    (asserts! (>= (len updated-platform-name) profile-display-name-minimum-characters) (err ERR-TEXTUAL-INPUT-CANNOT-BE-EMPTY))
    
    ;; Now use the validated input directly
    (var-set ecosystem-platform-identifier updated-platform-name)

    (print {
      ecosystem-operation: "administrative-platform-identifier-modification",
      updated-identifier: updated-platform-name,
      modifying-administrator: tx-sender,
      modification-block-height: stacks-block-height
    })

    (ok updated-platform-name)
  )
)

(define-public (toggle-ecosystem-operational-availability)
  (begin
    (try! (validate-ecosystem-administrator-privileges tx-sender))

    (let ((current-operational-status (var-get ecosystem-operational-availability-status))
          (updated-operational-status (not (var-get ecosystem-operational-availability-status))))
      (var-set ecosystem-operational-availability-status updated-operational-status)
      (print {
        ecosystem-operation: "administrative-operational-status-toggle",
        previous-status: current-operational-status,
        updated-status: updated-operational-status,
        status-modifying-administrator: tx-sender,
        status-change-block-height: stacks-block-height
      })

      (ok {
        previous-status: current-operational-status,
        new-status: updated-operational-status,
        changed-by: tx-sender
      })
    )
  )
)