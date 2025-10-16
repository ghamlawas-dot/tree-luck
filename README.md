
## Overview

TreeLuck is a revolutionary blockchain-based platform built on Stacks that incentivizes reforestation through gamified random rewards. The system combines environmental conservation with lottery mechanics, encouraging individuals and organizations to plant trees by offering randomized STX rewards, environmental badges, and special recognition for their tree-planting efforts.

## Mission Statement

**Growing forests through the thrill of chance** - TreeLuck transforms reforestation into an engaging, rewarding experience by combining environmental action with random reward mechanics, making tree planting both impactful and exciting.

## Key Features

### 🌱 Core Functionality
- **Tree Planting Registration**: Record verified tree planting activities with GPS coordinates
- **Random Reward System**: Lottery-based STX rewards for tree planters
- **Environmental Badges**: Collectible achievements for reforestation milestones
- **Lottery Pools**: Multiple reward pools based on tree species and planting locations
- **Verification System**: Community-driven verification of tree planting claims
- **Impact Tracking**: Monitor reforestation progress and environmental outcomes

### 🎯 Smart Contract Architecture

#### 1. Tree Registry Contract (`tree-registry.clar`)
- Register tree planting activities with detailed metadata
- Manage planter profiles and reforestation achievements
- Track tree species, planting locations, and survival status
- Issue environmental badges for conservation milestones
- Handle tree verification and validation processes

#### 2. Lottery Engine Contract (`lottery-engine.clar`)
- Manage multiple lottery pools with different reward structures
- Execute random reward distribution using block hash entropy
- Handle STX deposits for lottery funding
- Distribute prizes to lucky tree planters
- Track lottery statistics and winner history

## Technical Specifications

### Tree Planting Entry Structure
```clarity
{
  entry-id: uint,
  planter: principal,
  tree-species: (string-ascii 50),
  planting-location: (string-utf8 150),
  latitude: int,
  longitude: int,
  planting-date: uint,
  verification-status: (string-ascii 20),
  verified-by: (optional principal),
  survival-status: (string-ascii 20),
  lottery-eligible: bool,
  environmental-impact: uint,
  metadata-uri: (string-utf8 200)
}
```

### Planter Profile Structure
```clarity
{
  planter: principal,
  total-trees-planted: uint,
  verified-trees: uint,
  environmental-score: uint,
  badges-earned: (list 10 (string-ascii 30)),
  first-plant-date: uint,
  last-activity: uint,
  lottery-wins: uint,
  total-winnings: uint,
  reputation-score: uint
}
```

### Lottery Pool Structure
```clarity
{
  pool-id: uint,
  pool-name: (string-ascii 50),
  reward-amount: uint,
  entry-fee: uint,
  max-participants: uint,
  current-participants: uint,
  drawing-block: uint,
  status: (string-ascii 20),
  species-requirement: (optional (string-ascii 50)),
  minimum-trees: uint,
  winner: (optional principal)
}
```

## Environmental Badges

### 🏆 Achievement Categories
- **Seedling Starter**: Plant your first tree
- **Grove Guardian**: Plant 10 trees in a single location
- **Forest Builder**: Plant 50 trees total
- **Species Specialist**: Plant 5 different tree species
- **Canopy Creator**: Plant 100 trees total
- **Ecosystem Engineer**: Plant 500 trees total
- **Climate Champion**: Achieve high environmental impact score
- **Verification Volunteer**: Successfully verify other planters' trees
- **Lottery Legend**: Win 3 different lottery pools
- **Reforestation Royalty**: Plant 1,000 trees total

## Tree Species Categories

### 🌲 Supported Tree Types
- **Native Hardwoods**: Oak, maple, hickory, ash, elm
- **Coniferous**: Pine, fir, spruce, cedar, hemlock
- **Fruit Trees**: Apple, cherry, citrus, avocado, peach
- **Fast Growing**: Willow, poplar, bamboo, eucalyptus
- **Tropical**: Mahogany, teak, rubber, palm, banyan
- **Rare/Endangered**: Species requiring special conservation

## Lottery Mechanics

### 🎰 Reward System
- **Daily Draws**: Small rewards for recent tree planters
- **Weekly Jackpots**: Larger prizes for consistent planters
- **Species Bonuses**: Extra rewards for planting endangered species
- **Location Multipliers**: Higher rewards for priority reforestation areas
- **Streak Rewards**: Bonus entries for consecutive planting days
- **Community Challenges**: Special pools for group planting events

### 🎲 Random Selection Process
- Uses Stacks block hash entropy for true randomness
- Multiple selection rounds to ensure fairness
- Weighted entries based on environmental impact
- Anti-gaming measures to prevent manipulation
- Transparent on-chain verification of all draws

## Key Functions

### Tree Registry
- `register-tree-planting`: Record new tree planting activity
- `verify-planting`: Community verification of planting claims
- `update-survival-status`: Track tree survival over time
- `award-environmental-badge`: Grant achievement badges
- `get-planter-profile`: Retrieve planter statistics and achievements
- `calculate-environmental-impact`: Assess conservation contribution

### Lottery Engine
- `create-lottery-pool`: Setup new lottery with specific requirements
- `enter-lottery`: Register eligible tree planters for draws
- `execute-lottery-draw`: Perform random winner selection
- `fund-lottery-pool`: Add STX to reward pools
- `claim-lottery-winnings`: Winners claim their STX rewards
- `get-lottery-statistics`: View pool statistics and history

## Usage Examples

### Registering a Tree Planting
```clarity
(contract-call? .tree-registry register-tree-planting
  "oak" ;; tree species
  "Central Park, New York City"
  403785 ;; latitude * 10000 (40.3785° N)
  -739820 ;; longitude * 10000 (-73.9820° W)
  "https://treeluck.org/metadata/oak-001"
)
```

### Creating a Lottery Pool
```clarity
(contract-call? .lottery-engine create-lottery-pool
  "Weekly Native Species Jackpot"
  u5000000 ;; 50 STX reward
  u100000 ;; 1 STX entry fee
  u100 ;; max participants
  u1008 ;; drawing in ~1 week
  (some "oak") ;; requires oak trees
  u5 ;; minimum 5 trees to enter
)
```

### Entering a Lottery
```clarity
(contract-call? .lottery-engine enter-lottery
  u1 ;; pool ID
  u100000 ;; entry fee
)
```

### Verifying Tree Planting
```clarity
(contract-call? .tree-registry verify-planting
  u1 ;; entry ID
  true ;; verification approved
  "GPS coordinates and photos verified"
)
```

## Environmental Impact Metrics

### 🌍 Conservation Tracking
- **Total Trees Planted**: Global count across all participants
- **Species Diversity**: Number of different tree species planted
- **Geographic Coverage**: Locations and regions with active planting
- **Survival Rates**: Percentage of trees still alive after planting
- **CO2 Sequestration**: Estimated carbon absorption capacity
- **Biodiversity Impact**: Habitat creation and ecosystem enhancement

### 📊 Gamification Metrics
- **Participation Rates**: Daily/weekly active planters
- **Verification Accuracy**: Community validation success rates
- **Lottery Engagement**: Entry rates and pool participation
- **Badge Distribution**: Achievement unlock statistics
- **Reward Distribution**: Total STX distributed to planters

## Verification System

### ✅ Community Validation
- **Photo Evidence**: GPS-tagged images of planted trees
- **Location Verification**: Coordinate validation and cross-referencing
- **Peer Review**: Multiple community members verify each planting
- **Reputation Scoring**: Verifiers earn reputation for accurate validations
- **Dispute Resolution**: Process for challenging verification decisions

## Economic Model

### 💰 Tokenomics
- **Entry Fees**: Participants pay small STX fees to enter lotteries
- **Reward Pools**: Accumulated fees fund prize distributions
- **Platform Fees**: Small percentage for platform maintenance
- **Environmental Funds**: Portion donated to reforestation organizations
- **Verification Rewards**: Compensate community validators

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Basic understanding of Clarity smart contracts
- Knowledge of reforestation and environmental conservation
- STX wallet for participation

### Installation
```bash
git clone <repository-url>
cd tree-luck
npm install
```

### Testing
```bash
clarinet check
clarinet test
```

### Deployment
```bash
clarinet integrate
```

## Environmental Partnerships

TreeLuck seeks partnerships with:
- **Reforestation Organizations**: Arbor Day Foundation, One Tree Planted
- **Environmental NGOs**: WWF, Greenpeace, Sierra Club
- **Government Agencies**: Forest services, environmental departments
- **Educational Institutions**: Schools with environmental programs
- **Carbon Credit Organizations**: Verified carbon standard providers
- **Satellite Monitoring**: Tree survival and growth tracking services

## Impact Goals

### 🎯 Global Targets
- **1 Million Trees Planted**: First major milestone for global reforestation
- **10,000 Active Planters**: Engaged community of tree planters
- **100 Species Preserved**: Diversity of trees planted across ecosystems
- **$1M in Rewards**: STX distributed to incentivize planting
- **50 Countries**: Global reach across diverse environments

## Roadmap

- ✅ Core tree registration and verification system
- ✅ Random lottery reward distribution
- ✅ Environmental badge achievement system
- ✅ Community verification mechanism
- 🔄 Mobile app for easy tree registration
- 🔄 Satellite monitoring integration
- 🔄 Carbon credit certification
- 🔄 AI-powered tree species identification
- 🔄 Corporate sponsorship programs
- 🔄 Educational institution partnerships

## Contributing

We welcome contributions from:
- Environmental scientists and conservationists
- Blockchain developers and smart contract experts
- Community organizers and environmental advocates
- UX/UI designers for better user experience
- Data scientists for impact measurement

## Sustainability

TreeLuck promotes long-term environmental sustainability through:
- **Verified Impact**: Real tree planting with community validation
- **Species Diversity**: Encouraging planting of various native species
- **Geographic Distribution**: Spreading reforestation globally
- **Survival Tracking**: Monitoring long-term tree health
- **Educational Value**: Teaching environmental stewardship through gamification

## License

This project is licensed under the MIT License - promoting open-source environmental technology.

## Contact

For partnerships, technical questions, or reforestation inquiries, please contact our team.

---

**Plant trees, win prizes, save the planet! 🌳🎰🌍**