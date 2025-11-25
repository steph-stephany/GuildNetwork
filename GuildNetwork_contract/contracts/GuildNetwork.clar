;; title: GuildNetwork
;; version: 1.0.0
;; summary: Track guild/clan achievements across multiple games
;; description: High-performing guilds earn reputation that provides benefits in all partner games

;; constants
(define-constant CONTRACT-OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-GUILD-EXISTS (err u101))
(define-constant ERR-GUILD-NOT-FOUND (err u102))
(define-constant ERR-GAME-NOT-FOUND (err u103))
(define-constant ERR-INVALID-AMOUNT (err u104))
(define-constant ERR-ALREADY-MEMBER (err u105))
(define-constant ERR-NOT-MEMBER (err u106))
(define-constant ERR-GAME-EXISTS (err u107))

;; data vars
(define-data-var guild-id-nonce uint u0)
(define-data-var game-id-nonce uint u0)

;; data maps
;; Guild information
(define-map guilds
    { guild-id: uint }
    {
        name: (string-ascii 50),
        founder: principal,
        total-reputation: uint,
        member-count: uint,
        created-at: uint
    }
)

;; Guild members
(define-map guild-members
    { guild-id: uint, member: principal }
    { joined-at: uint, is-active: bool }
)

;; Member's guild (for quick lookup)
(define-map member-guild
    { member: principal }
    { guild-id: uint }
)

;; Partner games registry
(define-map partner-games
    { game-id: uint }
    {
        name: (string-ascii 50),
        game-contract: principal,
        is-active: bool,
        added-at: uint
    }
)

;; Guild achievements per game
(define-map guild-achievements
    { guild-id: uint, game-id: uint }
    {
        achievement-count: uint,
        reputation-earned: uint,
        last-updated: uint
    }
)

;; Game administrators (can report achievements)
(define-map game-admins
    { game-id: uint, admin: principal }
    { is-admin: bool }
)

;; public functions

;; Create a new guild
(define-public (create-guild (name (string-ascii 50)))
    (let
        (
            (new-guild-id (+ (var-get guild-id-nonce) u1))
            (sender tx-sender)
        )
        ;; Check if sender is already in a guild
        (asserts! (is-none (map-get? member-guild { member: sender })) ERR-ALREADY-MEMBER)

        ;; Create guild
        (map-set guilds
            { guild-id: new-guild-id }
            {
                name: name,
                founder: sender,
                total-reputation: u0,
                member-count: u1,
                created-at: stacks-block-height
            }
        )

        ;; Add founder as member
        (map-set guild-members
            { guild-id: new-guild-id, member: sender }
            { joined-at: stacks-block-height, is-active: true }
        )

        ;; Set member's guild
        (map-set member-guild
            { member: sender }
            { guild-id: new-guild-id }
        )

        ;; Increment nonce
        (var-set guild-id-nonce new-guild-id)

        (ok new-guild-id)
    )
)

;; Join a guild
(define-public (join-guild (guild-id uint))
    (let
        (
            (sender tx-sender)
            (guild-info (unwrap! (map-get? guilds { guild-id: guild-id }) ERR-GUILD-NOT-FOUND))
        )
        ;; Check if sender is already in a guild
        (asserts! (is-none (map-get? member-guild { member: sender })) ERR-ALREADY-MEMBER)

        ;; Add member
        (map-set guild-members
            { guild-id: guild-id, member: sender }
            { joined-at: stacks-block-height, is-active: true }
        )

        ;; Set member's guild
        (map-set member-guild
            { member: sender }
            { guild-id: guild-id }
        )

        ;; Update member count
        (map-set guilds
            { guild-id: guild-id }
            (merge guild-info { member-count: (+ (get member-count guild-info) u1) })
        )

        (ok true)
    )
)

;; Leave a guild
(define-public (leave-guild)
    (let
        (
            (sender tx-sender)
            (member-info (unwrap! (map-get? member-guild { member: sender }) ERR-NOT-MEMBER))
            (guild-id (get guild-id member-info))
            (guild-info (unwrap! (map-get? guilds { guild-id: guild-id }) ERR-GUILD-NOT-FOUND))
        )
        ;; Founder cannot leave their own guild
        (asserts! (not (is-eq sender (get founder guild-info))) ERR-NOT-AUTHORIZED)

        ;; Mark member as inactive
        (map-set guild-members
            { guild-id: guild-id, member: sender }
            { joined-at: stacks-block-height, is-active: false }
        )

        ;; Remove member's guild reference
        (map-delete member-guild { member: sender })

        ;; Update member count
        (map-set guilds
            { guild-id: guild-id }
            (merge guild-info { member-count: (- (get member-count guild-info) u1) })
        )

        (ok true)
    )
)

;; Register a partner game (contract owner only)
(define-public (register-game (name (string-ascii 50)) (game-contract principal))
    (let
        (
            (new-game-id (+ (var-get game-id-nonce) u1))
        )
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

        (map-set partner-games
            { game-id: new-game-id }
            {
                name: name,
                game-contract: game-contract,
                is-active: true,
                added-at: stacks-block-height
            }
        )

        (var-set game-id-nonce new-game-id)

        (ok new-game-id)
    )
)

;; Add game administrator
(define-public (add-game-admin (game-id uint) (admin principal))
    (begin
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)
        (asserts! (is-some (map-get? partner-games { game-id: game-id })) ERR-GAME-NOT-FOUND)

        (map-set game-admins
            { game-id: game-id, admin: admin }
            { is-admin: true }
        )

        (ok true)
    )
)

;; Report achievement for a guild (game admin only)
(define-public (report-achievement (guild-id uint) (game-id uint) (reputation-points uint))
    (let
        (
            (sender tx-sender)
            (guild-info (unwrap! (map-get? guilds { guild-id: guild-id }) ERR-GUILD-NOT-FOUND))
            (game-info (unwrap! (map-get? partner-games { game-id: game-id }) ERR-GAME-NOT-FOUND))
            (current-achievements (default-to
                { achievement-count: u0, reputation-earned: u0, last-updated: u0 }
                (map-get? guild-achievements { guild-id: guild-id, game-id: game-id })
            ))
            (is-admin (default-to false (get is-admin (map-get? game-admins { game-id: game-id, admin: sender }))))
        )
        ;; Check authorization
        (asserts! (or (is-eq sender CONTRACT-OWNER) is-admin) ERR-NOT-AUTHORIZED)
        (asserts! (> reputation-points u0) ERR-INVALID-AMOUNT)
        (asserts! (get is-active game-info) ERR-GAME-NOT-FOUND)

        ;; Update guild achievements
        (map-set guild-achievements
            { guild-id: guild-id, game-id: game-id }
            {
                achievement-count: (+ (get achievement-count current-achievements) u1),
                reputation-earned: (+ (get reputation-earned current-achievements) reputation-points),
                last-updated: stacks-block-height
            }
        )

        ;; Update guild total reputation
        (map-set guilds
            { guild-id: guild-id }
            (merge guild-info { total-reputation: (+ (get total-reputation guild-info) reputation-points) })
        )

        (ok true)
    )
)

;; Toggle game active status (contract owner only)
(define-public (toggle-game-status (game-id uint))
    (let
        (
            (game-info (unwrap! (map-get? partner-games { game-id: game-id }) ERR-GAME-NOT-FOUND))
        )
        (asserts! (is-eq tx-sender CONTRACT-OWNER) ERR-NOT-AUTHORIZED)

        (map-set partner-games
            { game-id: game-id }
            (merge game-info { is-active: (not (get is-active game-info)) })
        )

        (ok true)
    )
)

;; read only functions

;; Get guild information
(define-read-only (get-guild-info (guild-id uint))
    (map-get? guilds { guild-id: guild-id })
)

;; Get guild member info
(define-read-only (get-member-info (guild-id uint) (member principal))
    (map-get? guild-members { guild-id: guild-id, member: member })
)

;; Get member's current guild
(define-read-only (get-member-guild (member principal))
    (map-get? member-guild { member: member })
)

;; Get partner game info
(define-read-only (get-game-info (game-id uint))
    (map-get? partner-games { game-id: game-id })
)

;; Get guild achievements for a specific game
(define-read-only (get-guild-game-achievements (guild-id uint) (game-id uint))
    (map-get? guild-achievements { guild-id: guild-id, game-id: game-id })
)

;; Check if principal is a game admin
(define-read-only (is-game-admin (game-id uint) (admin principal))
    (default-to false (get is-admin (map-get? game-admins { game-id: game-id, admin: admin })))
)

;; Get current guild ID nonce
(define-read-only (get-guild-nonce)
    (ok (var-get guild-id-nonce))
)

;; Get current game ID nonce
(define-read-only (get-game-nonce)
    (ok (var-get game-id-nonce))
)

;; Check if member is in a guild
(define-read-only (is-guild-member (guild-id uint) (member principal))
    (match (map-get? guild-members { guild-id: guild-id, member: member })
        member-data (get is-active member-data)
        false
    )
)
