# Side Project Graveyard Memorial Service

A beautifully crafted dashboard honoring all the 'game-changing' ideas that died in your repos folder. This memorial service provides eternal rest for those ambitious projects that never saw the light of production.

## 🪦 Overview

The Side Project Graveyard Memorial Service is a blockchain-based memorial system built on the Stacks blockchain using Clarity smart contracts. It immortalizes the countless hours spent on side projects that never shipped, allowing developers to:

- Track hours spent designing pricing tiers for apps with zero users
- Count days spent debating tech stack choices before writing any actual code
- Preserve the memory of brilliant ideas that died in development hell

## 📋 Features

### Monetization Strategy Premature Optimizer
This contract tracks and memorializes the time developers spend perfecting monetization strategies, pricing tiers, and revenue models for applications that have exactly zero users. Features include:

- Record time spent on pricing strategy development
- Track different monetization models considered
- Monitor optimization efforts for non-existent user bases
- Calculate total hours invested in premature monetization planning

### Perfect Tech Stack Paralysis Monitor
This contract counts and immortalizes the days spent in analysis paralysis, debating technology choices without writing a single line of actual application code. Features include:

- Track days spent comparing databases (PostgreSQL vs MongoDB vs others)
- Record framework debates and comparisons
- Monitor technology evaluation cycles
- Calculate total decision paralysis duration
- Track the number of "final" tech stack decisions made

## 🏗️ Architecture

The project consists of two independent Clarity smart contracts:

1. **monetization-strategy-premature-optimizer.clar** - Manages monetization planning tracking
2. **perfect-tech-stack-paralysis-monitor.clar** - Manages tech stack decision paralysis

Both contracts operate independently with no cross-contract calls or trait dependencies, ensuring maximum simplicity and clarity.

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Node.js and npm (for development dependencies)
- Git for version control

### Installation

1. Clone the repository:
```bash
git clone https://github.com/ahmadzuzungi-hue/Side-Project-Graveyard-Memorial-Service.git
cd Side-Project-Graveyard-Memorial-Service
```

2. Install dependencies:
```bash
npm install
```

3. Check contract syntax:
```bash
clarinet check
```

### Development

Run tests:
```bash
npm test
```

Run Clarinet console:
```bash
clarinet console
```

## 📝 Contract Documentation

### Monetization Strategy Premature Optimizer

**Public Functions:**
- `record-monetization-effort`: Record time spent on monetization planning
- `get-total-hours`: Retrieve total hours spent on premature optimization
- `get-user-efforts`: Get all monetization efforts for a specific user
- `get-strategy-count`: Count number of strategies considered

**Read-Only Functions:**
- `get-effort-by-id`: Retrieve specific monetization effort details
- `calculate-wasted-potential`: Calculate opportunity cost of premature planning

### Perfect Tech Stack Paralysis Monitor

**Public Functions:**
- `start-tech-debate`: Begin tracking a new technology debate
- `end-tech-debate`: Close a debate and record decision
- `record-stack-change`: Document yet another "final" tech stack decision
- `get-total-paralysis-days`: Calculate total days in analysis paralysis

**Read-Only Functions:**
- `get-debate-by-id`: Retrieve specific debate details
- `get-user-debates`: List all debates for a user
- `calculate-decision-fatigue-score`: Measure decision-making inefficiency

## 🧪 Testing

The project uses Vitest for testing. Test files are located in the `tests/` directory:

```bash
npm test
```

## 📦 Project Structure

```
Side-Project-Graveyard-Memorial-Service/
├── contracts/
│   ├── monetization-strategy-premature-optimizer.clar
│   └── perfect-tech-stack-paralysis-monitor.clar
├── tests/
│   ├── monetization-strategy-premature-optimizer.test.ts
│   └── perfect-tech-stack-paralysis-monitor.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
├── vitest.config.js
└── README.md
```

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

## 📄 License

This project is open source and available under the MIT License.

## 🎯 Roadmap

- [ ] Add more memorial categories for different types of abandoned projects
- [ ] Implement project resurrection tracking
- [ ] Create a leaderboard of most hours wasted
- [ ] Add social features for commiserating with fellow developers
- [ ] Integration with GitHub to auto-detect abandoned repositories

## 💡 Inspiration

This project was born from the shared experience of every developer who has spent more time planning, optimizing, and perfecting their side projects than actually building them. May this memorial service provide comfort and closure.

## 🙏 Acknowledgments

- To all the side projects that never shipped
- To the countless hours spent in analysis paralysis
- To every developer who has 47 unfinished projects in their repos folder

---

*"In memory of all the MVPs that never became Minimum"*
