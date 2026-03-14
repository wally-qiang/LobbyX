;; LobbyX - Player-Driven Gaming Governance
;; Governs gaming server rulesets, tournament brackets, and competitive-season formats
;; through player-driven ballots on the Stacks blockchain.

;; ============================================================
;; CONSTANTS
;; ============================================================

(define-constant CONTRACT-OWNER tx-sender)

;; Error codes
(define-constant ERR-NOT-AUTHORIZED        (err u100))
(define-constant ERR-ALREADY-REGISTERED   (err u101))
(define-constant ERR-NOT-REGISTERED       (err u102))
(define-constant ERR-PROPOSAL-NOT-FOUND   (err u103))
(define-constant ERR-PROPOSAL-INACTIVE    (err u104))
(define-constant ERR-PROPOSAL-ACTIVE      (err u105))
(define-constant ERR-ALREADY-VOTED        (err u106))
(define-constant ERR-VOTING-CLOSED        (err u107))
(define-constant ERR-VOTING-OPEN          (err u108))
(define-constant ERR-INVALID-TYPE         (err u109))
(define-constant ERR-INVALID-PARAMS       (err u110))
(define-constant ERR-SEASON-NOT-FOUND     (err u111))
(define-constant ERR-BRACKET-NOT-FOUND    (err u112))
(define-constant ERR-ALREADY-ENROLLED     (err u113))
(define-constant ERR-NOT-ENROLLED         (err u114))
(define-constant ERR-SEASON-ACTIVE        (err u115))
(define-constant ERR-SEASON-CLOSED        (err u116))
(define-constant ERR-BRACKET-FULL         (err u117))
(define-constant ERR-INSUFFICIENT-RANK    (err u118))
(define-constant ERR-TRANSFER-FAILED      (err u119))

;; Proposal types
(define-constant PROPOSAL-TYPE-RULESET    u1)
(define-constant PROPOSAL-TYPE-BRACKET    u2)
(define-constant PROPOSAL-TYPE-SEASON     u3)
(define-constant PROPOSAL-TYPE-ADMIN      u4)

;; Voting durations (in blocks, ~10 min per block on Stacks)
(define-constant VOTE-DURATION-STANDARD   u144)  ;; ~1 day
(define-constant VOTE-DURATION-EXTENDED   u1008) ;; ~1 week
(define-constant QUORUM-PERCENT           u10)   ;; 10% of registered players
(define-constant PASS-THRESHOLD           u50)   ;; >50% yes votes to pass

;; Player ranks
(define-constant RANK-BRONZE   u1)
(define-constant RANK-SILVER   u2)
(define-constant RANK-GOLD     u3)
(define-constant RANK-PLATINUM u4)
(define-constant RANK-DIAMOND  u5)

;; Season statuses
(define-constant SEASON-STATUS-PENDING  u0)
(define-constant SEASON-STATUS-ACTIVE   u1)
(define-constant SEASON-STATUS-CLOSED   u2)

;; Bracket statuses
(define-constant BRACKET-STATUS-OPEN    u0)
(define-constant BRACKET-STATUS-ACTIVE  u1)
(define-constant BRACKET-STATUS-DONE    u2)

;; Default entry fee (in microSTX)
(define-constant DEFAULT-ENTRY-FEE u1000000) ;; 1 STX

;; ============================================================
;; DATA VARS
;; ============================================================

(define-data-var total-players       uint u0)
(define-data-var total-proposals     uint u0)
(define-data-var total-seasons       uint u0)
(define-data-var total-brackets      uint u0)
(define-data-var total-rulesets      uint u0)
(define-data-var total-matches       uint u0)
(define-data-var current-season-id   uint u0)
(define-data-var treasury-balance    uint u0)
(define-data-var min-rank-to-propose uint RANK-BRONZE)

;; ============================================================
;; DATA MAPS
;; ============================================================

;; Player registry
(define-map players
  { player: principal }
  {
    username:      (string-ascii 32),
    rank:          uint,
    score:         uint,
    wins:          uint,
    losses:        uint,
    registered-at: uint,
    active:        bool,
    voting-power:  uint
  }
)

;; Proposal storage
(define-map proposals
  { proposal-id: uint }
  {
    proposer:      principal,
    title:         (string-ascii 64),
    description:   (string-ascii 256),
    proposal-type: uint,
    yes-votes:     uint,
    no-votes:      uint,
    abstain-votes: uint,
    start-block:   uint,
    end-block:     uint,
    executed:      bool,
    passed:        bool,
    active:        bool,
    linked-id:     uint   ;; optional link to a season-id or bracket-id
  }
)

;; Vote records - prevents double voting
;; vote: 1=yes, 2=no, 3=abstain
(define-map vote-records
  { proposal-id: uint, voter: principal }
  { vote: uint, weight: uint, block-cast: uint }
)

;; Ruleset definitions
(define-map rulesets
  { ruleset-id: uint }
  {
    name:            (string-ascii 64),
    description:     (string-ascii 256),
    max-players:     uint,
    team-size:       uint,
    score-limit:     uint,
    time-limit:      uint,   ;; in seconds
    friendly-fire:   bool,
    respawn-enabled: bool,
    proposal-id:     uint,
    active:          bool,
    created-at:      uint
  }
)

;; Season definitions
(define-map seasons
  { season-id: uint }
  {
    name:              (string-ascii 64),
    ruleset-id:        uint,
    start-block:       uint,
    end-block:         uint,
    status:            uint,
    prize-pool:        uint,
    min-rank:          uint,
    max-participants:  uint,
    participant-count: uint,
    proposal-id:       uint,
    created-at:        uint
  }
)

;; Season enrollment
(define-map season-enrollments
  { season-id: uint, player: principal }
  { enrolled-at: uint, score: uint, active: bool }
)

;; Season leaderboard
(define-map season-scores
  { season-id: uint, player: principal }
  { wins: uint, losses: uint, points: uint }
)

;; Tournament bracket definitions
(define-map brackets
  { bracket-id: uint }
  {
    name:         (string-ascii 64),
    season-id:    uint,
    ruleset-id:   uint,
    bracket-type: uint,   ;; 1=single-elim, 2=double-elim, 3=round-robin
    max-teams:    uint,
    team-count:   uint,
    status:       uint,
    entry-fee:    uint,
    prize-pool:   uint,
    min-rank:     uint,
    proposal-id:  uint,
    start-block:  uint,
    created-at:   uint
  }
)

;; Bracket team enrollment
(define-map bracket-teams
  { bracket-id: uint, captain: principal }
  {
    team-name:    (string-ascii 32),
    member-count: uint,
    enrolled-at:  uint,
    eliminated:   bool,
    wins:         uint,
    losses:       uint
  }
)

;; Match records
(define-map matches
  { match-id: uint }
  {
    bracket-id:  uint,
    season-id:   uint,
    team-a:      principal,
    team-b:      principal,
    winner:      (optional principal),
    score-a:     uint,
    score-b:     uint,
    played-at:   uint,
    ruleset-id:  uint,
    reported-by: principal
  }
)

;; Admin list
(define-map admins
  { admin: principal }
  { added-at: uint, active: bool }
)

;; ============================================================
;; PRIVATE HELPERS
;; ============================================================

(define-private (is-owner)
  (is-eq tx-sender CONTRACT-OWNER)
)

(define-private (is-admin)
  (match (map-get? admins { admin: tx-sender })
    entry (get active entry)
    false
  )
)

(define-private (is-authorized)
  (or (is-owner) (is-admin))
)

(define-private (is-registered (player principal))
  (match (map-get? players { player: player })
    entry (get active entry)
    false
  )
)

(define-private (get-voting-power (player principal))
  (match (map-get? players { player: player })
    entry (get voting-power entry)
    u0
  )
)

(define-private (get-player-rank (player principal))
  (match (map-get? players { player: player })
    entry (get rank entry)
    u0
  )
)

(define-private (proposal-exists (proposal-id uint))
  (is-some (map-get? proposals { proposal-id: proposal-id }))
)

(define-private (voting-is-open (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    p (and
        (get active p)
        (>= stacks-block-height (get start-block p))
        (<= stacks-block-height (get end-block p))
      )
    false
  )
)

(define-private (calculate-voting-power (rank uint) (score uint))
  ;; Base power equals rank; small bonus capped at 5 for high scores
  (let ((bonus (/ score u1000)))
    (+ rank (if (> bonus u5) u5 bonus))
  )
)

(define-private (calculate-rank (score uint))
  (if (>= score u5000) RANK-DIAMOND
    (if (>= score u3000) RANK-PLATINUM
      (if (>= score u1500) RANK-GOLD
        (if (>= score u500) RANK-SILVER
          RANK-BRONZE
        )
      )
    )
  )
)

(define-private (has-quorum (yes-v uint) (no-v uint) (abstain-v uint))
  (let (
    (total-votes   (+ yes-v (+ no-v abstain-v)))
    (quorum-needed (/ (* (var-get total-players) QUORUM-PERCENT) u100))
  )
    (>= total-votes (if (< quorum-needed u1) u1 quorum-needed))
  )
)

(define-private (has-passed (yes-v uint) (no-v uint))
  (let ((total-decisive (+ yes-v no-v)))
    (if (is-eq total-decisive u0)
      false
      (> (* yes-v u100) (* total-decisive PASS-THRESHOLD))
    )
  )
)

;; ============================================================
;; PLAYER MANAGEMENT
;; ============================================================

;; Register a new player
(define-public (register-player (username (string-ascii 32)))
  (begin
    (asserts! (not (is-registered tx-sender)) ERR-ALREADY-REGISTERED)
    (asserts! (> (len username) u0) ERR-INVALID-PARAMS)
    (map-set players
      { player: tx-sender }
      {
        username:      username,
        rank:          RANK-BRONZE,
        score:         u0,
        wins:          u0,
        losses:        u0,
        registered-at: stacks-block-height,
        active:        true,
        voting-power:  u1
      }
    )
    (var-set total-players (+ (var-get total-players) u1))
    (ok true)
  )
)

;; Update player stats and recompute rank/voting-power (admin only)
(define-public (update-player-stats
    (player     principal)
    (new-score  uint)
    (new-wins   uint)
    (new-losses uint))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (is-registered player) ERR-NOT-REGISTERED)
    (let (
      (entry    (unwrap! (map-get? players { player: player }) ERR-NOT-REGISTERED))
      (new-rank (calculate-rank new-score))
      (new-vp   (calculate-voting-power new-rank new-score))
    )
      (map-set players
        { player: player }
        (merge entry {
          score:        new-score,
          wins:         new-wins,
          losses:       new-losses,
          rank:         new-rank,
          voting-power: new-vp
        })
      )
      (ok true)
    )
  )
)

;; Deactivate a player (admin or self)
(define-public (deactivate-player (player principal))
  (begin
    (asserts! (or (is-authorized) (is-eq tx-sender player)) ERR-NOT-AUTHORIZED)
    (asserts! (is-registered player) ERR-NOT-REGISTERED)
    (let ((entry (unwrap! (map-get? players { player: player }) ERR-NOT-REGISTERED)))
      (map-set players { player: player } (merge entry { active: false }))
      (var-set total-players (- (var-get total-players) u1))
      (ok true)
    )
  )
)

;; ============================================================
;; ADMIN MANAGEMENT
;; ============================================================

(define-public (add-admin (new-admin principal))
  (begin
    (asserts! (is-owner) ERR-NOT-AUTHORIZED)
    (map-set admins
      { admin: new-admin }
      { added-at: stacks-block-height, active: true }
    )
    (ok true)
  )
)

(define-public (remove-admin (admin principal))
  (begin
    (asserts! (is-owner) ERR-NOT-AUTHORIZED)
    (match (map-get? admins { admin: admin })
      entry (begin
        (map-set admins { admin: admin } (merge entry { active: false }))
        (ok true)
      )
      ERR-NOT-AUTHORIZED
    )
  )
)

;; ============================================================
;; PROPOSAL SYSTEM
;; ============================================================

;; Submit a governance proposal
(define-public (create-proposal
    (title         (string-ascii 64))
    (description   (string-ascii 256))
    (proposal-type uint)
    (extended-vote bool)
    (linked-id     uint))
  (begin
    (asserts! (is-registered tx-sender) ERR-NOT-REGISTERED)
    (asserts! (>= (get-player-rank tx-sender) (var-get min-rank-to-propose)) ERR-INSUFFICIENT-RANK)
    (asserts! (or
      (is-eq proposal-type PROPOSAL-TYPE-RULESET)
      (is-eq proposal-type PROPOSAL-TYPE-BRACKET)
      (is-eq proposal-type PROPOSAL-TYPE-SEASON)
      (is-eq proposal-type PROPOSAL-TYPE-ADMIN)
    ) ERR-INVALID-TYPE)
    (asserts! (> (len title) u0) ERR-INVALID-PARAMS)
    (let (
      (pid      (+ (var-get total-proposals) u1))
      (duration (if extended-vote VOTE-DURATION-EXTENDED VOTE-DURATION-STANDARD))
    )
      (map-set proposals
        { proposal-id: pid }
        {
          proposer:      tx-sender,
          title:         title,
          description:   description,
          proposal-type: proposal-type,
          yes-votes:     u0,
          no-votes:      u0,
          abstain-votes: u0,
          start-block:   stacks-block-height,
          end-block:     (+ stacks-block-height duration),
          executed:      false,
          passed:        false,
          active:        true,
          linked-id:     linked-id
        }
      )
      (var-set total-proposals pid)
      (ok pid)
    )
  )
)

;; Cast a vote on an active proposal (1=yes, 2=no, 3=abstain)
(define-public (cast-vote (proposal-id uint) (vote uint))
  (begin
    (asserts! (is-registered tx-sender) ERR-NOT-REGISTERED)
    (asserts! (proposal-exists proposal-id) ERR-PROPOSAL-NOT-FOUND)
    (asserts! (voting-is-open proposal-id) ERR-VOTING-CLOSED)
    (asserts! (is-none (map-get? vote-records { proposal-id: proposal-id, voter: tx-sender })) ERR-ALREADY-VOTED)
    (asserts! (or (is-eq vote u1) (is-eq vote u2) (is-eq vote u3)) ERR-INVALID-PARAMS)
    (let (
      (weight (get-voting-power tx-sender))
      (prop   (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND))
    )
      (map-set vote-records
        { proposal-id: proposal-id, voter: tx-sender }
        { vote: vote, weight: weight, block-cast: stacks-block-height }
      )
      (map-set proposals
        { proposal-id: proposal-id }
        (merge prop
          (if (is-eq vote u1)
            { yes-votes: (+ (get yes-votes prop) weight), no-votes: (get no-votes prop), abstain-votes: (get abstain-votes prop) }
            (if (is-eq vote u2)
              { yes-votes: (get yes-votes prop), no-votes: (+ (get no-votes prop) weight), abstain-votes: (get abstain-votes prop) }
              { yes-votes: (get yes-votes prop), no-votes: (get no-votes prop), abstain-votes: (+ (get abstain-votes prop) weight) }
            )
          )
        )
      )
      (ok true)
    )
  )
)

;; Finalize a proposal after its voting window closes
(define-public (finalize-proposal (proposal-id uint))
  (begin
    (asserts! (proposal-exists proposal-id) ERR-PROPOSAL-NOT-FOUND)
    (let ((prop (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND)))
      (asserts! (get active prop)                         ERR-PROPOSAL-INACTIVE)
      (asserts! (> stacks-block-height (get end-block prop)) ERR-VOTING-OPEN)
      (asserts! (not (get executed prop))                 ERR-PROPOSAL-INACTIVE)
      (let (
        (quorum-met (has-quorum (get yes-votes prop) (get no-votes prop) (get abstain-votes prop)))
        (did-pass   (and quorum-met (has-passed (get yes-votes prop) (get no-votes prop))))
      )
        (map-set proposals
          { proposal-id: proposal-id }
          (merge prop { executed: true, passed: did-pass, active: false })
        )
        (ok did-pass)
      )
    )
  )
)

;; Cancel an active proposal (proposer or admin)
(define-public (cancel-proposal (proposal-id uint))
  (begin
    (asserts! (proposal-exists proposal-id) ERR-PROPOSAL-NOT-FOUND)
    (let ((prop (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND)))
      (asserts! (get active prop) ERR-PROPOSAL-INACTIVE)
      (asserts! (or (is-authorized) (is-eq tx-sender (get proposer prop))) ERR-NOT-AUTHORIZED)
      (map-set proposals
        { proposal-id: proposal-id }
        (merge prop { active: false, executed: true, passed: false })
      )
      (ok true)
    )
  )
)

;; ============================================================
;; RULESET MANAGEMENT
;; ============================================================

;; Create a new ruleset backed by a passed proposal
(define-public (create-ruleset
    (name          (string-ascii 64))
    (description   (string-ascii 256))
    (max-players   uint)
    (team-size     uint)
    (score-limit   uint)
    (time-limit    uint)
    (friendly-fire bool)
    (respawn       bool)
    (proposal-id   uint))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (proposal-exists proposal-id) ERR-PROPOSAL-NOT-FOUND)
    (let ((prop (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND)))
      (asserts! (get passed prop) ERR-PROPOSAL-INACTIVE)
      (asserts! (is-eq (get proposal-type prop) PROPOSAL-TYPE-RULESET) ERR-INVALID-TYPE)
      (asserts! (> max-players u0) ERR-INVALID-PARAMS)
      (asserts! (> team-size u0)   ERR-INVALID-PARAMS)
      (let ((rid (+ (var-get total-rulesets) u1)))
        (map-set rulesets
          { ruleset-id: rid }
          {
            name:            name,
            description:     description,
            max-players:     max-players,
            team-size:       team-size,
            score-limit:     score-limit,
            time-limit:      time-limit,
            friendly-fire:   friendly-fire,
            respawn-enabled: respawn,
            proposal-id:     proposal-id,
            active:          true,
            created-at:      stacks-block-height
          }
        )
        (var-set total-rulesets rid)
        (ok rid)
      )
    )
  )
)

;; Deactivate a ruleset
(define-public (deactivate-ruleset (ruleset-id uint))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (match (map-get? rulesets { ruleset-id: ruleset-id })
      rs (begin
        (map-set rulesets { ruleset-id: ruleset-id } (merge rs { active: false }))
        (ok true)
      )
      ERR-INVALID-PARAMS
    )
  )
)

;; ============================================================
;; SEASON MANAGEMENT
;; ============================================================

;; Create a competitive season backed by a passed proposal
(define-public (create-season
    (name             (string-ascii 64))
    (ruleset-id       uint)
    (duration-blocks  uint)
    (prize-pool       uint)
    (min-rank         uint)
    (max-participants uint)
    (proposal-id      uint))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (proposal-exists proposal-id) ERR-PROPOSAL-NOT-FOUND)
    (let ((prop (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND)))
      (asserts! (get passed prop) ERR-PROPOSAL-INACTIVE)
      (asserts! (is-eq (get proposal-type prop) PROPOSAL-TYPE-SEASON) ERR-INVALID-TYPE)
      (asserts! (> duration-blocks u0)  ERR-INVALID-PARAMS)
      (asserts! (> max-participants u0) ERR-INVALID-PARAMS)
      (let ((sid (+ (var-get total-seasons) u1)))
        (map-set seasons
          { season-id: sid }
          {
            name:              name,
            ruleset-id:        ruleset-id,
            start-block:       stacks-block-height,
            end-block:         (+ stacks-block-height duration-blocks),
            status:            SEASON-STATUS-PENDING,
            prize-pool:        prize-pool,
            min-rank:          min-rank,
            max-participants:  max-participants,
            participant-count: u0,
            proposal-id:       proposal-id,
            created-at:        stacks-block-height
          }
        )
        (var-set total-seasons sid)
        (ok sid)
      )
    )
  )
)

;; Activate a pending season
(define-public (activate-season (season-id uint))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (match (map-get? seasons { season-id: season-id })
      s (begin
        (asserts! (is-eq (get status s) SEASON-STATUS-PENDING) ERR-SEASON-ACTIVE)
        (map-set seasons { season-id: season-id } (merge s { status: SEASON-STATUS-ACTIVE }))
        (var-set current-season-id season-id)
        (ok true)
      )
      ERR-SEASON-NOT-FOUND
    )
  )
)

;; Close an active season
(define-public (close-season (season-id uint))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (match (map-get? seasons { season-id: season-id })
      s (begin
        (asserts! (is-eq (get status s) SEASON-STATUS-ACTIVE) ERR-SEASON-CLOSED)
        (map-set seasons { season-id: season-id } (merge s { status: SEASON-STATUS-CLOSED }))
        (ok true)
      )
      ERR-SEASON-NOT-FOUND
    )
  )
)

;; Enroll current player in an active season
(define-public (enroll-in-season (season-id uint))
  (begin
    (asserts! (is-registered tx-sender) ERR-NOT-REGISTERED)
    (asserts! (is-none (map-get? season-enrollments { season-id: season-id, player: tx-sender })) ERR-ALREADY-ENROLLED)
    (match (map-get? seasons { season-id: season-id })
      s (begin
        (asserts! (is-eq (get status s) SEASON-STATUS-ACTIVE) ERR-SEASON-CLOSED)
        (asserts! (>= (get-player-rank tx-sender) (get min-rank s)) ERR-INSUFFICIENT-RANK)
        (asserts! (< (get participant-count s) (get max-participants s)) ERR-BRACKET-FULL)
        (map-set season-enrollments
          { season-id: season-id, player: tx-sender }
          { enrolled-at: stacks-block-height, score: u0, active: true }
        )
        (map-set season-scores
          { season-id: season-id, player: tx-sender }
          { wins: u0, losses: u0, points: u0 }
        )
        (map-set seasons
          { season-id: season-id }
          (merge s { participant-count: (+ (get participant-count s) u1) })
        )
        (ok true)
      )
      ERR-SEASON-NOT-FOUND
    )
  )
)

;; Update a player's season score (admin only)
(define-public (update-season-score
    (season-id uint)
    (player    principal)
    (wins      uint)
    (losses    uint)
    (points    uint))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (is-some (map-get? season-enrollments { season-id: season-id, player: player })) ERR-NOT-ENROLLED)
    (map-set season-scores
      { season-id: season-id, player: player }
      { wins: wins, losses: losses, points: points }
    )
    (ok true)
  )
)

;; ============================================================
;; TOURNAMENT BRACKET MANAGEMENT
;; ============================================================

;; Create a tournament bracket backed by a passed proposal
(define-public (create-bracket
    (name         (string-ascii 64))
    (season-id    uint)
    (ruleset-id   uint)
    (bracket-type uint)
    (max-teams    uint)
    (entry-fee    uint)
    (min-rank     uint)
    (start-block  uint)
    (proposal-id  uint))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (asserts! (proposal-exists proposal-id) ERR-PROPOSAL-NOT-FOUND)
    (let ((prop (unwrap! (map-get? proposals { proposal-id: proposal-id }) ERR-PROPOSAL-NOT-FOUND)))
      (asserts! (get passed prop) ERR-PROPOSAL-INACTIVE)
      (asserts! (is-eq (get proposal-type prop) PROPOSAL-TYPE-BRACKET) ERR-INVALID-TYPE)
      ;; bracket-type: 1=single-elim, 2=double-elim, 3=round-robin
      (asserts! (or (is-eq bracket-type u1) (is-eq bracket-type u2) (is-eq bracket-type u3)) ERR-INVALID-TYPE)
      (asserts! (> max-teams u1) ERR-INVALID-PARAMS)
      (asserts! (>= start-block stacks-block-height) ERR-INVALID-PARAMS)
      (let ((bid (+ (var-get total-brackets) u1)))
        (map-set brackets
          { bracket-id: bid }
          {
            name:         name,
            season-id:    season-id,
            ruleset-id:   ruleset-id,
            bracket-type: bracket-type,
            max-teams:    max-teams,
            team-count:   u0,
            status:       BRACKET-STATUS-OPEN,
            entry-fee:    entry-fee,
            prize-pool:   u0,
            min-rank:     min-rank,
            proposal-id:  proposal-id,
            start-block:  start-block,
            created-at:   stacks-block-height
          }
        )
        (var-set total-brackets bid)
        (ok bid)
      )
    )
  )
)

;; Enroll a team in an open bracket; captain pays entry fee in STX if required
(define-public (enroll-team (bracket-id uint) (team-name (string-ascii 32)))
  (begin
    (asserts! (is-registered tx-sender) ERR-NOT-REGISTERED)
    (asserts! (is-none (map-get? bracket-teams { bracket-id: bracket-id, captain: tx-sender })) ERR-ALREADY-ENROLLED)
    (match (map-get? brackets { bracket-id: bracket-id })
      b (begin
        (asserts! (is-eq (get status b) BRACKET-STATUS-OPEN) ERR-BRACKET-FULL)
        (asserts! (< (get team-count b) (get max-teams b)) ERR-BRACKET-FULL)
        (asserts! (>= (get-player-rank tx-sender) (get min-rank b)) ERR-INSUFFICIENT-RANK)
        ;; Collect entry fee when applicable
        (if (> (get entry-fee b) u0)
          (begin
            (try! (stx-transfer? (get entry-fee b) tx-sender (as-contract tx-sender)))
            (var-set treasury-balance (+ (var-get treasury-balance) (get entry-fee b)))
            (map-set brackets
              { bracket-id: bracket-id }
              (merge b { prize-pool: (+ (get prize-pool b) (get entry-fee b)) })
            )
          )
          true
        )
        (map-set bracket-teams
          { bracket-id: bracket-id, captain: tx-sender }
          {
            team-name:    team-name,
            member-count: u1,
            enrolled-at:  stacks-block-height,
            eliminated:   false,
            wins:         u0,
            losses:       u0
          }
        )
        (map-set brackets
          { bracket-id: bracket-id }
          (merge b { team-count: (+ (get team-count b) u1) })
        )
        (ok true)
      )
      ERR-BRACKET-NOT-FOUND
    )
  )
)

;; Start an open bracket (admin only)
(define-public (start-bracket (bracket-id uint))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (match (map-get? brackets { bracket-id: bracket-id })
      b (begin
        (asserts! (is-eq (get status b) BRACKET-STATUS-OPEN) ERR-BRACKET-FULL)
        (asserts! (> (get team-count b) u1) ERR-INVALID-PARAMS)
        (map-set brackets
          { bracket-id: bracket-id }
          (merge b { status: BRACKET-STATUS-ACTIVE })
        )
        (ok true)
      )
      ERR-BRACKET-NOT-FOUND
    )
  )
)

;; Report a match result for a bracket
(define-public (report-match
    (bracket-id uint)
    (season-id  uint)
    (team-a     principal)
    (team-b     principal)
    (score-a    uint)
    (score-b    uint)
    (ruleset-id uint))
  (begin
    (asserts! (or (is-authorized) (is-eq tx-sender team-a) (is-eq tx-sender team-b)) ERR-NOT-AUTHORIZED)
    (asserts! (not (is-eq team-a team-b)) ERR-INVALID-PARAMS)
    (let (
      (mid    (+ (var-get total-matches) u1))
      (winner (if (> score-a score-b) (some team-a)
                (if (> score-b score-a) (some team-b)
                  none
                )
              ))
    )
      (map-set matches
        { match-id: mid }
        {
          bracket-id:  bracket-id,
          season-id:   season-id,
          team-a:      team-a,
          team-b:      team-b,
          winner:      winner,
          score-a:     score-a,
          score-b:     score-b,
          played-at:   stacks-block-height,
          ruleset-id:  ruleset-id,
          reported-by: tx-sender
        }
      )
      (var-set total-matches mid)
      ;; Update bracket team win/loss records based on winner
      (match winner
        w (begin
          (if (is-eq w team-a)
            (begin
              (match (map-get? bracket-teams { bracket-id: bracket-id, captain: team-a })
                ta (map-set bracket-teams
                     { bracket-id: bracket-id, captain: team-a }
                     (merge ta { wins: (+ (get wins ta) u1) }))
                true
              )
              (match (map-get? bracket-teams { bracket-id: bracket-id, captain: team-b })
                tb (map-set bracket-teams
                     { bracket-id: bracket-id, captain: team-b }
                     (merge tb { losses: (+ (get losses tb) u1), eliminated: true }))
                true
              )
            )
            (begin
              (match (map-get? bracket-teams { bracket-id: bracket-id, captain: team-b })
                tb (map-set bracket-teams
                     { bracket-id: bracket-id, captain: team-b }
                     (merge tb { wins: (+ (get wins tb) u1) }))
                true
              )
              (match (map-get? bracket-teams { bracket-id: bracket-id, captain: team-a })
                ta (map-set bracket-teams
                     { bracket-id: bracket-id, captain: team-a }
                     (merge ta { losses: (+ (get losses ta) u1), eliminated: true }))
                true
              )
            )
          )
          (ok mid)
        )
        (ok mid)
      )
    )
  )
)

;; Close bracket, award prize pool to the winning captain (admin only)
(define-public (close-bracket (bracket-id uint) (winner-captain principal))
  (begin
    (asserts! (is-authorized) ERR-NOT-AUTHORIZED)
    (match (map-get? brackets { bracket-id: bracket-id })
      b (begin
        (asserts! (is-eq (get status b) BRACKET-STATUS-ACTIVE) ERR-BRACKET-NOT-FOUND)
        (let ((prize (get prize-pool b)))
          (if (> prize u0)
            (begin
              (try! (as-contract (stx-transfer? prize tx-sender winner-captain)))
              (var-set treasury-balance (- (var-get treasury-balance) prize))
            )
            true
          )
          (map-set brackets
            { bracket-id: bracket-id }
            (merge b { status: BRACKET-STATUS-DONE, prize-pool: u0 })
          )
          (ok true)
        )
      )
      ERR-BRACKET-NOT-FOUND
    )
  )
)

;; ============================================================
;; GOVERNANCE CONFIG
;; ============================================================

;; Set the minimum rank required to submit proposals
(define-public (set-min-rank-to-propose (new-min-rank uint))
  (begin
    (asserts! (is-owner) ERR-NOT-AUTHORIZED)
    (asserts! (<= new-min-rank RANK-DIAMOND) ERR-INVALID-PARAMS)
    (var-set min-rank-to-propose new-min-rank)
    (ok true)
  )
)

;; Withdraw excess treasury funds (owner only)
(define-public (withdraw-treasury (amount uint) (recipient principal))
  (begin
    (asserts! (is-owner) ERR-NOT-AUTHORIZED)
    (asserts! (<= amount (var-get treasury-balance)) ERR-INVALID-PARAMS)
    (try! (as-contract (stx-transfer? amount tx-sender recipient)))
    (var-set treasury-balance (- (var-get treasury-balance) amount))
    (ok true)
  )
)

;; ============================================================
;; READ-ONLY FUNCTIONS
;; ============================================================

(define-read-only (get-player (player principal))
  (map-get? players { player: player })
)

(define-read-only (get-proposal (proposal-id uint))
  (map-get? proposals { proposal-id: proposal-id })
)

(define-read-only (get-vote (proposal-id uint) (voter principal))
  (map-get? vote-records { proposal-id: proposal-id, voter: voter })
)

(define-read-only (get-ruleset (ruleset-id uint))
  (map-get? rulesets { ruleset-id: ruleset-id })
)

(define-read-only (get-season (season-id uint))
  (map-get? seasons { season-id: season-id })
)

(define-read-only (get-season-enrollment (season-id uint) (player principal))
  (map-get? season-enrollments { season-id: season-id, player: player })
)

(define-read-only (get-season-score (season-id uint) (player principal))
  (map-get? season-scores { season-id: season-id, player: player })
)

(define-read-only (get-bracket (bracket-id uint))
  (map-get? brackets { bracket-id: bracket-id })
)

(define-read-only (get-bracket-team (bracket-id uint) (captain principal))
  (map-get? bracket-teams { bracket-id: bracket-id, captain: captain })
)

(define-read-only (get-match (match-id uint))
  (map-get? matches { match-id: match-id })
)

(define-read-only (get-stats)
  {
    total-players:   (var-get total-players),
    total-proposals: (var-get total-proposals),
    total-seasons:   (var-get total-seasons),
    total-brackets:  (var-get total-brackets),
    total-rulesets:  (var-get total-rulesets),
    total-matches:   (var-get total-matches),
    current-season:  (var-get current-season-id),
    treasury:        (var-get treasury-balance)
  }
)

(define-read-only (get-proposal-result (proposal-id uint))
  (match (map-get? proposals { proposal-id: proposal-id })
    p {
      passed:        (get passed p),
      executed:      (get executed p),
      yes-votes:     (get yes-votes p),
      no-votes:      (get no-votes p),
      abstain-votes: (get abstain-votes p),
      quorum-met:    (has-quorum (get yes-votes p) (get no-votes p) (get abstain-votes p))
    }
    {
      passed:        false,
      executed:      false,
      yes-votes:     u0,
      no-votes:      u0,
      abstain-votes: u0,
      quorum-met:    false
    }
  )
)

(define-read-only (can-vote (proposal-id uint) (player principal))
  (and
    (is-registered player)
    (voting-is-open proposal-id)
    (is-none (map-get? vote-records { proposal-id: proposal-id, voter: player }))
  )
)

(define-read-only (is-admin-check (addr principal))
  (match (map-get? admins { admin: addr })
    entry (get active entry)
    false
  )
)
