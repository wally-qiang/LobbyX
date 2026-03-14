# LobbyX

Player-driven governance for gaming servers, tournament brackets, and competitive seasons on the Stacks blockchain.

---

## Description

LobbyX is a Clarity smart contract that puts the power of game governance into the hands of players. Registered participants submit and vote on proposals that directly shape server rulesets, tournament bracket formats, and competitive season structures. Weighted voting, rank-gated participation, and on-chain treasury management ensure that the community controls every aspect of competitive play transparently and verifiably.

---

## Features

- **Player Registry** — Players register with a username and receive a Bronze rank and base voting power. Stats, rank, and voting power update as they compete.
- **Rank System** — Five tiers (Bronze, Silver, Gold, Platinum, Diamond) calculated from cumulative score. Rank gates proposal submission and season or bracket enrollment.
- **Weighted Governance** — Voting power scales with rank and score. Proposals pass only when quorum is reached and more than 50% of decisive votes are in favour.
- **Proposal Types** — Four proposal categories: Ruleset, Bracket, Season, and Admin. Standard votes run for approximately one day; extended votes run for approximately one week.
- **Ruleset Management** — Admins create rulesets backed by passed proposals, defining max players, team size, score limits, time limits, friendly fire, and respawn rules.
- **Competitive Seasons** — Seasons are created from passed proposals, can be activated and closed by admins, and track per-player wins, losses, and points on a leaderboard.
- **Tournament Brackets** — Three bracket formats (single-elimination, double-elimination, round-robin). Teams pay an STX entry fee that accumulates into a prize pool distributed to the winner at close.
- **On-chain Treasury** — Entry fees flow into a contract-held treasury. The contract owner can withdraw surplus funds to any recipient.
- **Admin Roles** — The contract owner can appoint and remove admins who share operational privileges for stats updates, season lifecycle, bracket management, and match reporting.

---

## Contract Functions

### Player Management

#### `register-player`

| Parameter | Type | Description |
|-----------|------|-------------|
| `username` | `string-ascii 32` | Display name for the player |

Registers the transaction sender as a new player with Bronze rank and a voting power of 1. Fails if the sender is already registered or the username is empty.

---

#### `update-player-stats`

| Parameter | Type | Description |
|-----------|------|-------------|
| `player` | `principal` | Address of the player to update |
| `new-score` | `uint` | Updated cumulative score |
| `new-wins` | `uint` | Updated win count |
| `new-losses` | `uint` | Updated loss count |

Admin-only. Recalculates rank and voting power from the new score and stores the updated profile.

---

#### `deactivate-player`

| Parameter | Type | Description |
|-----------|------|-------------|
| `player` | `principal` | Address of the player to deactivate |

Marks a player as inactive and decrements the total player count. Callable by the player themselves or by an admin.

---

### Admin Management

#### `add-admin`

| Parameter | Type | Description |
|-----------|------|-------------|
| `new-admin` | `principal` | Address to grant admin privileges |

Owner-only. Adds the given address to the admin map with active status.

---

#### `remove-admin`

| Parameter | Type | Description |
|-----------|------|-------------|
| `admin` | `principal` | Address to revoke admin privileges from |

Owner-only. Sets the admin entry to inactive.

---

### Proposal System

#### `create-proposal`

| Parameter | Type | Description |
|-----------|------|-------------|
| `title` | `string-ascii 64` | Short title for the proposal |
| `description` | `string-ascii 256` | Full description of the change being proposed |
| `proposal-type` | `uint` | 1 = Ruleset, 2 = Bracket, 3 = Season, 4 = Admin |
| `extended-vote` | `bool` | `true` for a one-week window, `false` for one day |
| `linked-id` | `uint` | Optional reference to a season or bracket ID |

Registered players at or above the minimum proposal rank may submit governance proposals. Returns the new proposal ID.

---

#### `cast-vote`

| Parameter | Type | Description |
|-----------|------|-------------|
| `proposal-id` | `uint` | ID of the proposal to vote on |
| `vote` | `uint` | 1 = Yes, 2 = No, 3 = Abstain |

Casts a weighted vote on an active proposal. Each player may vote only once. Voting power at the time of the vote is recorded and applied to the tally.

---

#### `finalize-proposal`

| Parameter | Type | Description |
|-----------|------|-------------|
| `proposal-id` | `uint` | ID of the proposal to finalize |

Callable by anyone once the voting window has closed. Checks quorum (10% of registered players) and the pass threshold (>50% of yes/no votes). Marks the proposal as executed and stores the outcome. Returns `true` if the proposal passed.

---

#### `cancel-proposal`

| Parameter | Type | Description |
|-----------|------|-------------|
| `proposal-id` | `uint` | ID of the proposal to cancel |

Cancels an active proposal before finalization. Callable by the original proposer or any admin.

---

### Ruleset Management

#### `create-ruleset`

| Parameter | Type | Description |
|-----------|------|-------------|
| `name` | `string-ascii 64` | Ruleset name |
| `description` | `string-ascii 256` | Ruleset description |
| `max-players` | `uint` | Maximum number of players in a match |
| `team-size` | `uint` | Players per team |
| `score-limit` | `uint` | Score cap for a match |
| `time-limit` | `uint` | Time limit in seconds |
| `friendly-fire` | `bool` | Whether friendly fire is enabled |
| `respawn` | `bool` | Whether respawning is enabled |
| `proposal-id` | `uint` | ID of the passed Ruleset proposal |

Admin-only. Creates a new ruleset record linked to a passed Ruleset proposal. Returns the new ruleset ID.

---

#### `deactivate-ruleset`

| Parameter | Type | Description |
|-----------|------|-------------|
| `ruleset-id` | `uint` | ID of the ruleset to deactivate |

Admin-only. Marks the ruleset as inactive.

---

### Season Management

#### `create-season`

| Parameter | Type | Description |
|-----------|------|-------------|
| `name` | `string-ascii 64` | Season name |
| `ruleset-id` | `uint` | Ruleset governing this season |
| `duration-blocks` | `uint` | Length of the season in blocks |
| `prize-pool` | `uint` | Initial prize pool in microSTX |
| `min-rank` | `uint` | Minimum rank required to enroll |
| `max-participants` | `uint` | Cap on enrolled players |
| `proposal-id` | `uint` | ID of the passed Season proposal |

Admin-only. Creates a season in Pending status. Returns the new season ID.

---

#### `activate-season`

| Parameter | Type | Description |
|-----------|------|-------------|
| `season-id` | `uint` | ID of the season to activate |

Admin-only. Transitions a Pending season to Active and sets it as the current season.

---

#### `close-season`

| Parameter | Type | Description |
|-----------|------|-------------|
| `season-id` | `uint` | ID of the season to close |

Admin-only. Transitions an Active season to Closed.

---

#### `enroll-in-season`

| Parameter | Type | Description |
|-----------|------|-------------|
| `season-id` | `uint` | ID of the active season to join |

Registered players meeting the minimum rank requirement may enroll in an active season if the participant cap has not been reached. Initialises the player's season score record.

---

#### `update-season-score`

| Parameter | Type | Description |
|-----------|------|-------------|
| `season-id` | `uint` | ID of the season |
| `player` | `principal` | Address of the enrolled player |
| `wins` | `uint` | Updated win count |
| `losses` | `uint` | Updated loss count |
| `points` | `uint` | Updated points total |

Admin-only. Updates a player's standing on the season leaderboard.

---

### Tournament Bracket Management

#### `create-bracket`

| Parameter | Type | Description |
|-----------|------|-------------|
| `name` | `string-ascii 64` | Bracket name |
| `season-id` | `uint` | Parent season ID |
| `ruleset-id` | `uint` | Ruleset governing matches |
| `bracket-type` | `uint` | 1 = Single-elimination, 2 = Double-elimination, 3 = Round-robin |
| `max-teams` | `uint` | Maximum number of teams |
| `entry-fee` | `uint` | Entry fee per team in microSTX |
| `min-rank` | `uint` | Minimum captain rank to enroll |
| `start-block` | `uint` | Scheduled start block height |
| `proposal-id` | `uint` | ID of the passed Bracket proposal |

Admin-only. Creates a bracket in Open status. Returns the new bracket ID.

---

#### `enroll-team`

| Parameter | Type | Description |
|-----------|------|-------------|
| `bracket-id` | `uint` | ID of the bracket to join |
| `team-name` | `string-ascii 32` | Name for the team |

Registered players meeting the minimum rank requirement may enroll as team captains in an Open bracket. If an entry fee is set, the fee is transferred from the sender to the contract and added to the bracket prize pool.

---

#### `start-bracket`

| Parameter | Type | Description |
|-----------|------|-------------|
| `bracket-id` | `uint` | ID of the bracket to start |

Admin-only. Transitions an Open bracket with at least two enrolled teams to Active status.

---

#### `report-match`

| Parameter | Type | Description |
|-----------|------|-------------|
| `bracket-id` | `uint` | ID of the bracket |
| `season-id` | `uint` | ID of the parent season |
| `team-a` | `principal` | Captain address of the first team |
| `team-b` | `principal` | Captain address of the second team |
| `score-a` | `uint` | Score for team A |
| `score-b` | `uint` | Score for team B |
| `ruleset-id` | `uint` | Ruleset used for the match |

Callable by an admin or either team captain. Records the match result, determines the winner by score, and updates each team's win/loss record. A draw leaves both teams uneliminat ed. Returns the new match ID.

---

#### `close-bracket`

| Parameter | Type | Description |
|-----------|------|-------------|
| `bracket-id` | `uint` | ID of the bracket to close |
| `winner-captain` | `principal` | Address of the winning team captain |

Admin-only. Transfers the full prize pool from the contract to the winning captain, sets bracket status to Done, and zeroes the prize pool.

---

### Governance Configuration

#### `set-min-rank-to-propose`

| Parameter | Type | Description |
|-----------|------|-------------|
| `new-min-rank` | `uint` | Minimum rank value (1–5) |

Owner-only. Sets the minimum rank a player must hold before they can submit a proposal.

---

#### `withdraw-treasury`

| Parameter | Type | Description |
|-----------|------|-------------|
| `amount` | `uint` | Amount in microSTX to withdraw |
| `recipient` | `principal` | Address to receive the funds |

Owner-only. Transfers surplus treasury funds to any recipient, provided the balance covers the requested amount.

---

### Read-Only Functions

| Function | Parameters | Returns |
|----------|-----------|---------|
| `get-player` | `player: principal` | Full player record or `none` |
| `get-proposal` | `proposal-id: uint` | Full proposal record or `none` |
| `get-vote` | `proposal-id: uint`, `voter: principal` | Vote record or `none` |
| `get-ruleset` | `ruleset-id: uint` | Full ruleset record or `none` |
| `get-season` | `season-id: uint` | Full season record or `none` |
| `get-season-enrollment` | `season-id: uint`, `player: principal` | Enrollment record or `none` |
| `get-season-score` | `season-id: uint`, `player: principal` | Score record or `none` |
| `get-bracket` | `bracket-id: uint` | Full bracket record or `none` |
| `get-bracket-team` | `bracket-id: uint`, `captain: principal` | Team record or `none` |
| `get-match` | `match-id: uint` | Full match record or `none` |
| `get-stats` | — | Aggregate contract statistics |
| `get-proposal-result` | `proposal-id: uint` | Outcome summary including quorum status |
| `can-vote` | `proposal-id: uint`, `player: principal` | `true` if the player can still cast a vote |
| `is-admin-check` | `addr: principal` | `true` if the address is an active admin |

---

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Caller lacks the required permission |
| u101 | ERR-ALREADY-REGISTERED | Player is already registered |
| u102 | ERR-NOT-REGISTERED | Player is not registered |
| u103 | ERR-PROPOSAL-NOT-FOUND | Proposal ID does not exist |
| u104 | ERR-PROPOSAL-INACTIVE | Proposal is no longer active |
| u105 | ERR-PROPOSAL-ACTIVE | Proposal is still active |
| u106 | ERR-ALREADY-VOTED | Player has already voted on this proposal |
| u107 | ERR-VOTING-CLOSED | Voting window has ended |
| u108 | ERR-VOTING-OPEN | Voting window has not ended yet |
| u109 | ERR-INVALID-TYPE | Unsupported proposal or bracket type |
| u110 | ERR-INVALID-PARAMS | One or more parameters are invalid |
| u111 | ERR-SEASON-NOT-FOUND | Season ID does not exist |
| u112 | ERR-BRACKET-NOT-FOUND | Bracket ID does not exist |
| u113 | ERR-ALREADY-ENROLLED | Already enrolled in this season or bracket |
| u114 | ERR-NOT-ENROLLED | Not enrolled in this season |
| u115 | ERR-SEASON-ACTIVE | Season is already active |
| u116 | ERR-SEASON-CLOSED | Season is closed |
| u117 | ERR-BRACKET-FULL | Bracket has reached its team or participant cap |
| u118 | ERR-INSUFFICIENT-RANK | Player rank is below the required minimum |
| u119 | ERR-TRANSFER-FAILED | STX transfer failed |

---

## Rank Thresholds

| Rank | Constant | Minimum Score |
|------|----------|---------------|
| Bronze | 1 | 0 |
| Silver | 2 | 500 |
| Gold | 3 | 1500 |
| Platinum | 4 | 3000 |
| Diamond | 5 | 5000 |

Voting power is calculated as: `rank + min(floor(score / 1000), 5)`.

---

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v2 or later
- [Node.js](https://nodejs.org/) v18 or later (for Clarinet toolchain)
- [Stacks CLI](https://docs.stacks.co/docs/cli) (optional, for manual deployments)

### Clone and Initialise

```bash
git clone https://github.com/your-org/lobbyx.git
cd lobbyx
clarinet check
```

### Project Structure

```
lobbyx/
├── contracts/
│   └── lobbyx.clar
├── tests/
│   └── lobbyx_test.ts
├── Clarinet.toml
└── README.md
```

### Add the Contract to Clarinet.toml

```toml
[contracts.lobbyx]
path = "contracts/lobbyx.clar"
clarity_version = 2
epoch = "2.5"
```

### Run Tests

```bash
clarinet test
```

### Start a Local Console Session

```bash
clarinet console
```

Inside the console you can interact with the contract immediately:

```clarity
(contract-call? .lobbyx register-player "alice")
(contract-call? .lobbyx get-stats)
```

---

## Deployment

### Testnet

1. Generate or import a Stacks wallet and fund it with testnet STX from the [Stacks faucet](https://explorer.hiro.so/sandbox/faucet?chain=testnet).

2. Configure your deployment network in `settings/Testnet.toml`:

```toml
[network]
name = "testnet"

[accounts.deployer]
mnemonic = "your twenty four word mnemonic phrase here"
```

3. Generate a deployment plan:

```bash
clarinet deployments generate --testnet
```

4. Apply the deployment:

```bash
clarinet deployments apply --testnet
```

### Mainnet

1. Ensure the deploying account holds enough STX to cover the contract deployment fee. Large contracts may require several STX.

2. Configure `settings/Mainnet.toml` with your deployer mnemonic.

3. Generate and review the mainnet deployment plan:

```bash
clarinet deployments generate --mainnet
```

4. Apply after careful review:

```bash
clarinet deployments apply --mainnet
```

The contract address will be `<deployer-address>.lobbyx`. All governance actions are then callable by players and admins via the Stacks API, any compatible wallet, or the Hiro Explorer sandbox.

---

## Governance Workflow

The typical lifecycle for introducing a change is:

1. A registered player of sufficient rank calls `create-proposal` with the appropriate type and an optional reference to a season or bracket.
2. During the voting window, registered players call `cast-vote` with their preferred option.
3. Once the window closes, anyone calls `finalize-proposal` to record the outcome on-chain.
4. If the proposal passed, an admin uses it as the authority reference when calling `create-ruleset`, `create-season`, or `create-bracket`.

---

## Security Considerations

- The contract owner key should be held in cold storage. Owner privileges are limited to adding and removing admins, setting the minimum proposal rank, and withdrawing treasury surplus.
- Match results can be reported by either team captain, which makes disputed results possible. A future upgrade may introduce a two-party confirmation or an arbitration proposal type.
- Entry fees are held entirely by the contract. Prize pool disbursement is manual and admin-controlled; ensure bracket closure happens promptly after the final match is reported.
- All voting power and rank calculations are deterministic and based solely on on-chain data, preventing off-chain manipulation.

---

## License

MIT