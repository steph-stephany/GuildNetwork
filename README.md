# GuildNetwork

A decentralized guild reputation system built on the Stacks blockchain that tracks guild and clan achievements across multiple games. High-performing guilds earn reputation points that provide benefits across all partner games, creating a unified gaming experience.

## Overview

GuildNetwork enables gaming guilds to build a cross-platform reputation that follows them across multiple partner games. When guilds achieve milestones in one game, they earn reputation points that unlock benefits and recognition in other partner games, fostering a connected gaming ecosystem.

## Features

- **Guild Management**: Create and manage gaming guilds with membership tracking
- **Cross-Game Reputation**: Accumulate reputation points across multiple partner games
- **Achievement Tracking**: Record guild achievements per game with detailed statistics
- **Partner Game Registry**: Register and manage partner games in the network
- **Decentralized Administration**: Game administrators can report achievements independently
- **Member Management**: Join or leave guilds with automatic reputation tracking
- **Active/Inactive Status**: Toggle game participation status for partner games

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Contract Version**: 1.0.0
- **Clarity Version**: 3
- **Epoch**: Latest

### Data Structures

#### Guilds
- Guild ID (unique identifier)
- Name (up to 50 ASCII characters)
- Founder (principal address)
- Total reputation points
- Member count
- Creation block height

#### Partner Games
- Game ID (unique identifier)
- Name (up to 50 ASCII characters)
- Game contract (principal address)
- Active status
- Registration block height

#### Guild Achievements
- Achievement count per game
- Reputation earned per game
- Last update block height

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity smart contract development tool
- [Node.js](https://nodejs.org/) (v14 or higher)
- [Git](https://git-scm.com/)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GuildNetwork
```

2. Navigate to the contract directory:
```bash
cd GuildNetwork_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run tests (if available):
```bash
clarinet test
```

## Usage Examples

### Creating a Guild

```clarity
(contract-call? .GuildNetwork create-guild "Elite Warriors")
```

Returns the new guild ID upon success.

### Joining a Guild

```clarity
(contract-call? .GuildNetwork join-guild u1)
```

Adds the caller as a member of guild with ID 1.

### Leaving a Guild

```clarity
(contract-call? .GuildNetwork leave-guild)
```

Removes the caller from their current guild. Note: Founders cannot leave their own guild.

### Registering a Partner Game (Owner Only)

```clarity
(contract-call? .GuildNetwork register-game "Fantasy Quest" 'SP2PABAF9FTAJYNFZH93XENAJ8FVY99RRM50D2JG9)
```

Registers a new partner game and returns the game ID.

### Reporting Guild Achievement (Game Admin Only)

```clarity
(contract-call? .GuildNetwork report-achievement u1 u1 u100)
```

Reports an achievement for guild 1 in game 1, awarding 100 reputation points.

### Querying Guild Information

```clarity
(contract-call? .GuildNetwork get-guild-info u1)
```

Returns complete guild information including name, founder, reputation, and member count.

### Checking Member Status

```clarity
(contract-call? .GuildNetwork is-guild-member u1 'SP2PABAF9FTAJYNFZH93XENAJ8FVY99RRM50D2JG9)
```

Returns true if the principal is an active member of the specified guild.

## Contract Functions Documentation

### Public Functions

#### create-guild
```clarity
(define-public (create-guild (name (string-ascii 50))))
```
Creates a new guild with the caller as founder.
- **Parameters**: Guild name (max 50 ASCII characters)
- **Returns**: Guild ID on success
- **Errors**: ERR-ALREADY-MEMBER if caller is already in a guild

#### join-guild
```clarity
(define-public (join-guild (guild-id uint)))
```
Adds the caller as a member to an existing guild.
- **Parameters**: Guild ID to join
- **Returns**: true on success
- **Errors**: ERR-GUILD-NOT-FOUND, ERR-ALREADY-MEMBER

#### leave-guild
```clarity
(define-public (leave-guild))
```
Removes the caller from their current guild.
- **Parameters**: None
- **Returns**: true on success
- **Errors**: ERR-NOT-MEMBER, ERR-NOT-AUTHORIZED (founders cannot leave)

#### register-game
```clarity
(define-public (register-game (name (string-ascii 50)) (game-contract principal)))
```
Registers a new partner game (contract owner only).
- **Parameters**: Game name, game contract principal
- **Returns**: Game ID on success
- **Errors**: ERR-NOT-AUTHORIZED

#### add-game-admin
```clarity
(define-public (add-game-admin (game-id uint) (admin principal)))
```
Grants game administrator privileges (contract owner only).
- **Parameters**: Game ID, admin principal
- **Returns**: true on success
- **Errors**: ERR-NOT-AUTHORIZED, ERR-GAME-NOT-FOUND

#### report-achievement
```clarity
(define-public (report-achievement (guild-id uint) (game-id uint) (reputation-points uint)))
```
Records a guild achievement and awards reputation (game admin or owner only).
- **Parameters**: Guild ID, game ID, reputation points to award
- **Returns**: true on success
- **Errors**: ERR-NOT-AUTHORIZED, ERR-GUILD-NOT-FOUND, ERR-GAME-NOT-FOUND, ERR-INVALID-AMOUNT

#### toggle-game-status
```clarity
(define-public (toggle-game-status (game-id uint)))
```
Toggles a partner game's active status (contract owner only).
- **Parameters**: Game ID
- **Returns**: true on success
- **Errors**: ERR-NOT-AUTHORIZED, ERR-GAME-NOT-FOUND

### Read-Only Functions

#### get-guild-info
```clarity
(define-read-only (get-guild-info (guild-id uint)))
```
Retrieves complete guild information.
- **Returns**: Guild data or none

#### get-member-info
```clarity
(define-read-only (get-member-info (guild-id uint) (member principal)))
```
Retrieves member information for a specific guild.
- **Returns**: Member data or none

#### get-member-guild
```clarity
(define-read-only (get-member-guild (member principal)))
```
Finds which guild a member belongs to.
- **Returns**: Guild ID or none

#### get-game-info
```clarity
(define-read-only (get-game-info (game-id uint)))
```
Retrieves partner game information.
- **Returns**: Game data or none

#### get-guild-game-achievements
```clarity
(define-read-only (get-guild-game-achievements (guild-id uint) (game-id uint)))
```
Retrieves guild's achievements for a specific game.
- **Returns**: Achievement data or none

#### is-game-admin
```clarity
(define-read-only (is-game-admin (game-id uint) (admin principal)))
```
Checks if a principal is a game administrator.
- **Returns**: Boolean

#### get-guild-nonce
```clarity
(define-read-only (get-guild-nonce))
```
Returns the current guild ID counter.
- **Returns**: Current nonce value

#### get-game-nonce
```clarity
(define-read-only (get-game-nonce))
```
Returns the current game ID counter.
- **Returns**: Current nonce value

#### is-guild-member
```clarity
(define-read-only (is-guild-member (guild-id uint) (member principal)))
```
Checks if a principal is an active member of a guild.
- **Returns**: Boolean

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | ERR-NOT-AUTHORIZED | Caller lacks required permissions |
| u101 | ERR-GUILD-EXISTS | Guild already exists |
| u102 | ERR-GUILD-NOT-FOUND | Guild does not exist |
| u103 | ERR-GAME-NOT-FOUND | Game does not exist or is inactive |
| u104 | ERR-INVALID-AMOUNT | Invalid reputation amount (must be > 0) |
| u105 | ERR-ALREADY-MEMBER | Already a member of a guild |
| u106 | ERR-NOT-MEMBER | Not a member of any guild |
| u107 | ERR-GAME-EXISTS | Game already exists |

## Deployment Guide

### Testnet Deployment

1. Configure your testnet settings in `GuildNetwork_contract/settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Configure mainnet settings in `GuildNetwork_contract/settings/Mainnet.toml`

2. Review and audit the contract thoroughly

3. Deploy using Clarinet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

### Post-Deployment Steps

1. Record the deployed contract address
2. Register initial partner games using `register-game`
3. Assign game administrators using `add-game-admin`
4. Communicate contract address to partner game developers
5. Monitor contract activity and reputation distribution

## Security Notes

### Access Control

- **Contract Owner**: The deploying address has exclusive rights to register games, add administrators, and toggle game status
- **Game Administrators**: Only authorized admins can report achievements for their respective games
- **Guild Founders**: Cannot leave their own guilds to maintain guild continuity

### Best Practices

1. **Game Administrator Verification**: Thoroughly vet game administrators before granting permissions
2. **Reputation Point Calibration**: Establish clear guidelines for reputation point values across games
3. **Regular Audits**: Monitor achievement reporting for anomalies or abuse
4. **Contract Immutability**: Once deployed, the contract cannot be modified. Test thoroughly on testnet
5. **Principal Verification**: Always verify principal addresses before granting administrative access

### Known Limitations

- Members can only belong to one guild at a time
- Guild founders cannot leave their guilds (consider transferring ownership in future versions)
- No built-in mechanism for guild dissolution
- Reputation points are additive only (no decay or reduction mechanism)
- Game contracts are registered by principal address but not automatically verified

### Recommendations

1. Implement additional off-chain verification for achievement authenticity
2. Consider implementing a guild transfer mechanism for founders
3. Establish a governance process for dispute resolution
4. Monitor reputation inflation across the network
5. Implement rate limiting for achievement reporting in partner games

## Architecture

### Contract Flow

```
User Actions          Guild Operations        Game Integration
     |                      |                        |
     v                      v                        v
create-guild -----> Guild Created -------> register-game
     |                      |                        |
join-guild -------> Member Added                     |
     |                      |                        |
     |                      v                        v
     |              Guild Active ---------> add-game-admin
     |                      |                        |
     |                      |                        v
     |                      |              report-achievement
     |                      |                        |
     |                      v<-----------------------+
     |              Reputation Updated
     |                      |
leave-guild ------> Member Removed
```

### Integration with Partner Games

Partner games should implement the following integration pattern:

1. Register with the GuildNetwork contract
2. Assign game administrators who can report achievements
3. Define achievement criteria and reputation values
4. Call `report-achievement` when guilds complete achievements
5. Query guild reputation to provide in-game benefits

## Development

### Local Testing

```bash
clarinet console
```

Test contract functions in the interactive console:

```clarity
(contract-call? .GuildNetwork create-guild "Test Guild")
(contract-call? .GuildNetwork get-guild-info u1)
```

### Running Analysis

```bash
clarinet check
```

This runs the static analysis passes defined in `Clarinet.toml`.

## Contributing

Contributions are welcome. Please follow these guidelines:

1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Ensure all tests pass
5. Submit a pull request with a clear description

## License

Specify your license here.

## Support

For issues, questions, or suggestions:
- Open an issue in the repository
- Contact the development team
- Review documentation and examples

## Roadmap

Potential future enhancements:

- Guild reputation decay mechanism
- Guild founder ownership transfer
- Multi-signature guild management
- Achievement verification system
- Reputation-based guild tiers
- Cross-chain guild bridging
- Guild treasury functionality
- Tournament and competition support

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language.
