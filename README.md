# DecentraFeed: Blockchain-Powered Social Media Platform

DecentraFeed is a revolutionary social media platform that combines blockchain technology, AI moderation, and zero-knowledge proofs to create a truly decentralized and user-controlled social experience.

## Key Innovations

1. **Self-Sovereign Identity**
   - NFT-based user profiles (ERC-721)
   - Reputation system tied to user behavior
   - Verified accounts through blockchain attestations

2. **Tokenized Attention Economy**
   - AttentionToken (ERC-20) rewards quality content
   - Staking mechanism to promote content
   - Governance through token-based voting

3. **AI-Powered Moderation**
   - BERT-based toxicity detection
   - Automated content flagging and removal
   - Federated learning for continuous improvement

4. **Privacy-Preserving Interactions**
   - Zero-knowledge proofs for private content
   - Encrypted content storage on IPFS
   - Selective content sharing

5. **Decentralized Architecture**
   - Ethereum-based smart contracts
   - IPFS for content storage
   - Dockerized microservices

## Technical Stack

```mermaid
graph TD
    A[Frontend] -->|React, TypeScript, Vite| B[Smart Contracts]
    A -->|ethers.js| C[IPFS]
    D[AI Moderation] -->|Python, TensorFlow| B
    D --> C
    E[Docker] -->|Orchestration| A
    E --> B
    E --> D
    E --> F[Ganache]
    E --> C
```

## Getting Started

### Prerequisites
- Node.js v18+
- Python 3.10+
- Docker
- MetaMask wallet

### Installation
```bash
# Clone repository
git clone https://github.com/yourusername/decentrafeed.git
cd decentrafeed

# Install dependencies
cd smart-contracts && npm install
cd ../ai-moderation && pip install -r requirements.txt
cd ../frontend && npm install

# Start services
docker-compose up -d
```

### Configuration
1. Create `.env` files in each directory with necessary keys
2. Deploy smart contracts to Ethereum testnet:
```bash
cd smart-contracts
npx hardhat run scripts/deploy.js --network sepolia
```

### Running the Application
```bash
# Start frontend
cd frontend
npm run dev

# Start AI moderation service
cd ../ai-moderation
python moderation.py
```

## Usage
1. Connect your MetaMask wallet
2. Create your DecentraProfile NFT
3. Stake ATTENTION tokens to create posts
4. Earn tokens through engagement and quality content
5. Access private content using zero-knowledge proofs

## Roadmap
- [ ] Implement federated learning for AI models
- [ ] Add DAO governance for platform decisions
- [ ] Integrate cross-chain compatibility
- [ ] Develop mobile applications
- [ ] Create content discovery algorithm
- [ ] Implement end-to-end encrypted messaging

## License
MIT License - see [LICENSE](LICENSE) for details