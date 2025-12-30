# **Comprehensive technical digest and architectural roadmap for the Nouns v4 protocol transition**

The evolution of the Nouns DAO protocol, from its inception as a pioneering generative NFT experiment to its current state as a modular, forkable governance framework, represents one of the most sophisticated trajectories in decentralized autonomous organization design. The current technical landscape, defined largely by the V3 upgrade and the subsequent Wyoming DUNA (Decentralized Unincorporated Nonprofit Association) legal wrapper, provides a robust foundation for the proposed "v4" protocol shift.1 This report provides a detailed analysis of the technical feasibility, architectural implications, and implementation strategies required to upgrade an existing Nouns Fork (specifically Fork 1 or Fork 2\) to a radically decentralized v4 model characterized by individualized treasury contracts, dual-capital auctions, and governance-contingent incentive tokens.

## **Historical context and the transition to modular governance**

The Nouns protocol has historically progressed through significant logic iterations, each addressing specific coordination failures or scaling challenges. The V1 logic, based on a fork of Compound Governance, established the "One Noun, Every 24 Hours" auction cadence and the basic proposal/vote mechanism.2 However, as the treasury grew—reaching peaks of over 28,000 ETH—vulnerabilities in the fixed-quorum and central-treasury model became apparent.3

### **The V2 and V3 protocol enhancements**

The upgrade to V2 introduced dynamic quorum parameters, which adjusted the required voting threshold as a function of "Against" votes, thereby mitigating voter apathy and preventing minority-led treasury raids.6 It also implemented a gas refund mechanism for voters, recognizing that high transaction costs on Ethereum mainnet were a primary deterrent to participation in governance.6

The V3 upgrade was the most structurally significant, introducing the Nouns Fork mechanism as a minority protection tool.1 This feature allowed a quorum of 20% of token holders to signal an exit, essentially splitting the DAO and its treasury proportionally into a new instance.8 Technically, this required a migration from the original non-upgradeable Treasury (Executor V1) to an upgradeable Treasury V2 (at address 0xb1a32FC9F9D8b2cf86C068Cae13108809547ef71), which could handle complex asset distributions without manual intervention.1

| Protocol Version | Key Governance Innovations | Treasury Architecture | Implementation Patterns |
| :---- | :---- | :---- | :---- |
| V1 | Compound Fork, 24h Auctions | Non-upgradeable Timelock (Executor V1) | Standard Transparent Proxy |
| V2 | Dynamic Quorum, Gas Refunds | Non-upgradeable Timelock | Storage Slot Preservation |
| V3 | Nouns Fork, Propose-by-Signature | Upgradeable Treasury V2 1 | UUPS / Transparent Hybrid |
| DUNA (V3.x) | Streams-based protection 10 | StreamEscrow Integration | Legal Wrapper Compliance 2 |

The proposed v4 protocol represents a departure from the "centralized treasury" model of V1-V3, moving toward a "Hub and Spoke" or "Individualized Vault" architecture that isolates funds at the per-winner level.

## **Technical analysis of Fork 1 and Fork 2 upgradeability**

The "brain dump" indicates that the project aims to upgrade an existing Nouns Fork (identical in code for Fork 1 and Fork 2\) to maintain the provenance of the tokens. This is technically feasible because the forks utilize the V3 code suite, which was designed for upgradeability through proxy implementation swaps.8

### **Circular administration and access control**

A unique feature of the Nouns architecture is its circular administration. In the fork contracts, the central Governor contract’s admin is the fork’s Treasury, and the Treasury’s admin is the Governor. This recursive loop ensures that no administrative change can occur without a successful DAO proposal.1

To execute a logic swap (e.g., using functions 18 and 19 on the proxy, which correspond to upgradeTo and upgradeToAndCall), a proposal must be passed by the token holders.11 Since "Noah" (the lead forked proposer) holds the required tokens for the proposal to pass, the technical primary risk is not the lack of authority, but rather the potential for renounced ownership. If the administration of these proxies was renounced to a zero address or a dead contract, the implementation would be frozen.12 However, provided the Governor and Treasury remain mutually administrative, a logic swap to the v4 protocol can be orchestrated by a single proposal that instructs the Treasury to update the Governor and the Auction House.9

### **Storage slot integrity in V3 forks**

When upgrading from V3 logic to v4 logic within the existing Fork 1/2 proxies, the preservation of storage slots is the most critical constraint. Nouns Fork logic (NounsDAOLogicV3) inherited a specific storage layout from V2, adding variables for the forking mechanism.1 Any v4 implementation must maintain the same inheritance chain or use storage gaps to avoid overwriting existing state data such as proposalCount, votingDelay, or the mapping of token IDs.14

The V3 Treasury implementation used the UUPS (Universal Upgradeable Proxy Standard) pattern for its logic contracts, which places the upgradeTo function within the implementation itself.8 This requires the v4 implementation to also implement the UUPS proxiableUUID and authorization logic to remain upgradeable in the future.8

## **Paradigm shift: The individualized treasury architecture**

The v4 proposal suggests removing the central treasury entirely. Instead, each individual auction winner receives a contract they own and control, from which the Governor can still pull funds. This architectural shift addresses the "honeypot" risk inherent in central treasuries, where a malicious majority can vote to drain funds for personal gain.1

### **Individualized winner vaults**

The technical implementation of this feature involves a factory pattern integrated into the NounsAuctionHouse contract. In V1-V3, the settleCurrentAndCreateNewAuction function transfers 100% of the maxBid to the Treasury.2 In v4, this logic would be modified to:

1. Deploy a new "WinnerVault" proxy for the auction winner.  
2. Transfer the winning bid (ETH) to this new vault.  
3. Set the vault's owner to the winner's address.  
4. Register the vault in a VaultRegistry that allows the Governor to call pullFunds functions.

This structure effectively creates a "Distributed Treasury." The Governor remains the "Central Hub" for decision-making, but "Spoke" contracts hold the actual liquidity. This isolation provides an inherent ragequit mechanism: if a user disagrees with a proposal, they can potentially move to protect their own vault's funds or cancel their involvement, similar to the stream-based minority protection seen in mainnet Proposal 708\.10

### **Governance pull rights and liquidity management**

A significant challenge for individualized treasuries is managing collective spend. If the DAO passes a proposal to fund a 100 ETH project, the Governor must pull 100 ETH from the winner vaults. If each vault only holds 30 ETH (the current average auction price), the Governor must execute multiple "pull" transactions across various vaults.3

To optimize gas and efficiency, the Governor contract would need a logic to iterate through vaults starting from the most recent or those with the highest balances. Alternatively, the vaults could utilize a "Streaming Push" model where they continuously stream a portion of their funds to a "Buffer Contract" for smaller proposals, while large spends require a direct pull from the spokes.9

## **Dual-capital auctions: Financial vs. human capital**

The v4 proposal introduces an auction mechanism that accepts both Financial Capital (ETH) and Human Capital (Builder sponsorship). This is a technical expansion of the "Prop House" model, where the community allocates funds based on project merit rather than capital bids.18

### **The Infinite Prop House mechanism**

In the v4 auctionhouse, voters can sponsor builders in a continuous, on-chain queue. At the end of each 24-hour auction cycle, the protocol must decide between the highest ETH bidder and the top-sponsored builder.

The decision logic can be modeled as follows:

* $B\_{eth}$: The highest financial bid in the AuctionHouse.  
* $H\_{build}$: The sponsorship score of the top builder, derived from a community voting sub-system.  
* $T\_{quorum}$: A dynamic threshold representing the minimum community support required to "override" a financial bid.6

If $H\_{build} \> T\_{quorum} \\cdot B\_{eth}$ (or a similar community-defined ratio), the top builder receives the Noun for free (or for a minimal fee), and the ETH bid is returned to the bidder. If the threshold is not met, the auction defaults to the ETH bidder.

### **Technical implementation of builder sponsorship**

This requires a new storage state within the NounsAuctionHouse implementation to track "Builder Candidates" and "Sponsorship Votes." Because Nouns tokens represent voting power, the AuctionHouse must be able to query the NounsToken contract to verify the weight of each sponsorship vote.2 To prevent spam, candidate entry could require a small deposit in ETH or a minimum threshold of initial sponsorship, mirroring the "Propose-by-Signature" requirements in V3.1

## **Governance incentives and the stipend token**

The v4 model proposes 100% of auction proceeds fund governance incentives, replacing the "Client Incentives" model of V3.19 This is implemented via a separate token from the Nouns NFT, referred to as a "stipend token".

### **Tax on accumulation and Sybil resistance**

The stipend token is designed to create a "tax on Noun accumulation" by limiting issuance to one stipend token per person. This effectively implements a sub-linear or flat reward curve, where a whale holding 50 Nouns receives the same stipend as a holder of 1 Noun.20

To enforce "one stipend token per person" on-chain, the protocol must integrate some form of identity verification (e.g., Gitcoin Passport, WorldID) or a community-led attestation layer.21 Without this, a whale can simply split their 50 Nouns across 50 wallets to claim 50 stipends, nullifying the intended "tax".23

### **The "Vote-to-Earn" logic**

The distribution of the stipend is contingent on active participation: a user must vote "For" or "Against" on a proposal to receive their stipend. This creates a direct financial incentive to engage in governance, countering the trend of "voter apathy" observed in many large-scale DAOs.20

Technically, the NounsDAOLogic contract’s castVote functions would be modified to include a hook to the StipendToken contract:

Solidity

function castVote(uint256 proposalId, uint8 support) external {  
    \_castVote(msg.sender, proposalId, support);  
    if (stipendToken.eligible(msg.sender)) {  
        stipendToken.distributeIncentive(msg.sender);  
    }  
}

This logic ensures that only "meaningful" participation (voting on an actual proposal) triggers the reward. Abstaining from a vote would not qualify for the stipend, forcing participants to take a stance.

## **Analysis of the Wyoming DUNA legal structure**

Nouns DAO has recently transitioned to a Wyoming Decentralized Unincorporated Nonprofit Association (DUNA) structure.2 This transition has profound technical implications for the v4 protocol, particularly regarding how it handles treasury funds and member distributions.2

### **Regulatory compliance and smart contract design**

Under the DUNA framework, the DAO is recognized as a legal entity capable of holding property and entering contracts, but it must operate as a nonprofit.2 This influenced the development of Proposal 708, which replaced the forking mechanism with "cancellable streams".10 In Proposal 708, 80% of auction proceeds are escrowed and streamed to the DAO over 2.7 years; if a holder "ragequits," they return their Noun and receive the unstreamed portion of their specific bid.10

The v4 individualized treasury model aligns well with these legal requirements. By isolating funds in individual contracts, the protocol can precisely track "who" owns "what" portion of the collective capital, making it easier to handle tax compliance and regulatory audits.25

| DUNA Compliance Factor | Smart Contract Implementation | V4 Alignment |
| :---- | :---- | :---- |
| Limited Liability | On-chain legal wrapper 25 | Inherited from Fork 1/2 |
| Non-equity coord. | Token-based governance 26 | Maintained |
| Member Distribution | Streaming / individualized vaults | Stronger via spoke-vaults |
| Legal Administrator | Multi-sig or elected natural person | Interfaced via Governor 25 |

The stipend token, however, must be carefully designed to ensure it is not classified as an equity interest or a dividend, which would violate the nonprofit status of the DUNA.2 Framing it as an "engagement reward" or "governance compensation" is essential for legal durability.27

## **Upgrade roadmap: Step-by-step implementation for Forks**

Upgrading Fork 1 or Fork 2 to the v4 protocol requires a meticulous execution plan to manage the "Governor-Treasury Loop" and ensure data safety.

### **Phase I: Logic development and auditing**

The first step is the development of the three core v4 logic contracts:

1. **NounsDAOLogicV4:** Implements the stipend token distribution hook and the "pull" logic for collective spend.  
2. **NounsAuctionHouseV4:** Implements the dual-capital (Human/Financial) settlement logic and the individualized vault factory.  
3. **WinnerVault implementation:** A lean, secure contract meant to be cloned for each auction winner.

Given the complexity, these contracts must undergo a rigorous audit, specifically looking for storage collisions with the V3 variables in Fork 1/2.7

### **Phase II: The upgrade proposal orchestration**

A single DAO proposal can be used to execute the entire protocol shift. The proposal must contain the following actions (subject to the 10-transaction limit) 9:

1. **NounsDAOProxy.\_setImplementation(NounsDAOLogicV4)**: Swaps the governor logic.  
2. **NounsAuctionHouseProxy.\_setImplementation(NounsAuctionHouseV4)**: Swaps the auction logic.  
3. **NounsDAOLogicV4.initializeV4(...)**: Configures the new governance parameters, such as the builder sponsorship threshold.  
4. **NounsAuctionHouseV4.initializeV4(...)**: Sets the addresses for the WinnerVault template and the StipendToken contract.  
5. **Treasury.transferOwnership(NounsDAOLogicV4)**: If the Treasury (Executor) logic is also being swapped to a "Hub" model, this ensures the Governor proxy retains administrative control.

### **Phase III: State migration and token deployment**

Once the proxies are upgraded, the StipendToken (ERC-20) must be deployed and initialized. If existing treasury funds from the fork are to be used to seed the initial stipend pool, a transfer call from the Treasury to the StipendToken contract must be included in a follow-up proposal.9

## **Technical risks and second-order implications**

The shift to a v4 individualized treasury model introduces several non-obvious risks and architectural trade-offs.

### **Fragmented liquidity and gas costs**

As identified, pulling funds from hundreds of individualized spoke contracts is more gas-intensive than pulling from a single NounsDAOExecutor.19 If gas prices spike on mainnet, the cost of executing a large funding proposal could become prohibitive.

To mitigate this, the v4 Governor should implement a "Threshold Pull" mechanism:

* Small proposals (\< 5 ETH) are funded by a central "Operations Buffer" seeded by a percentage of each auction.  
* Large proposals (\> 50 ETH) utilize the "distributed pull" from winner vaults.  
* The protocol could use multicall or a batching contract to execute these pulls in a single transaction.

### **Sybil resistance of the stipend token**

The "tax on accumulation" depends entirely on the effectiveness of the one-per-person check for stipend tokens. If this check is weak, the incentive mechanism will be gamed by whales, leading to a "governance attack" where a minority controls both the Nouns and the stipend pool.16

Integrating a decentralized identity (DID) solution is necessary, but it introduces a dependency on external protocols. If the chosen DID protocol is compromised or changes its API, the Nouns v4 stipend mechanism could break.21

### **Valuation of human capital**

The dual-capital auction requires the DAO to continuously evaluate the "value" of builders against ETH bids. This introduces a significant governance load. If the DAO must vote every 24 hours on whether to accept a builder or an ETH bid, voter fatigue will accelerate.20

A potential solution is an "Automatic Human Capital Selection" logic:

* Builders accrue "Sponsorship Points" over time.  
* If a builder's points exceed the rolling 7-day average of ETH bids by $X\\%$, the protocol automatically assigns the Noun to the builder at auction settlement without an explicit vote.

## **Action plan for the stakeholder call**

For the upcoming call with Elad (Verbs/Nouns core) and the Raid Guild team, the following technical checklist should guide the discussion:

1. **Storage Gap Audit:** Request the current storage layout map of Fork 1 and Fork 2\. Compare it against the mainnet V3 implementation to identify any fork-specific custom variables that could cause slot collisions during the v4 upgrade.8  
2. **UUPS Capability:** Confirm if the Fork 1/2 Treasury (Executor) is currently a UUPS proxy. This is critical for the upgradeToAndCall strategy.8  
3. **Delayed Governance Status:** Check if the "delayed governance" period for the target forks has expired. If it hasn't, the DAO cannot pass the upgrade proposal yet.8  
4. **Individual Vault Gas Efficiency:** Discuss the use of MinimalProxy (EIP-1167) or Clones for the individualized winner contracts to minimize deployment costs during auction settlement.29  
5. **Stipend Token Sybil Resistance:** Solicit Elad’s perspective on identity verification. Does the Verbs team have a preferred DID integration for Nouns-based identity?21

## **Comparative analysis of auctionhouse settlement logic**

The v4 dual-capital auction requires a fundamental rewrite of the settlement process. The following table compares the mainnet V3/DUNA settlement logic with the proposed v4 logic.

| Settlement Feature | Mainnet V3 / DUNA | Proposed V4 Protocol |
| :---- | :---- | :---- |
| **Asset Distribution** | 20% to Treasury, 80% to StreamEscrow 10 | 100% to Individualized Winner Vault |
| **Winner Type** | Highest ETH Bidder | Highest ETH Bidder OR Top Sponsored Builder |
| **Settlement Default** | Financial (ETH) | Financial (ETH) |
| **Incentive Trigger** | Client Reward (fixed %) 19 | Stipend Token (issued to active voters) |
| **Governance Role** | Propose/Vote on treasury spend | Propose/Vote \+ "Pull" funds from Spokes |

## **Impact on token provenance and history**

The primary motivation for upgrading the Fork 1/2 suite rather than deploying a fresh set of contracts is "provenance". By performing an in-place upgrade:

* The existing Noun NFT IDs (and their unique art/metadata) remain intact.31  
* The historical record of the fork's creation and early governance remains visible on-chain.4  
* The "Noah" address retains its established voting power without needing to bridge or swap tokens.

This approach preserves the social and financial capital accumulated within the fork while allowing the community to experiment with the v4 "no-central-treasury" vision.

## **Technical foundations of the "v4" logic contracts**

The following section outlines the necessary modifications for the core logic components.

### **NounsAuctionHouseV4 implementation**

The settleAuction function must be overhauled. It currently looks like this (pseudo-code):

Solidity

function \_settleAuction() internal {  
    IAuctionHouse.Auction memory \_auction \= auction;  
    // transfer ETH to treasury  
    executor.sendETH{value: \_auction.amount}(executorAddress);  
    // mint noun to winner  
    nounsToken.mint(\_auction.bidder, \_auction.nounId);  
}

The v4 modification would require:

Solidity

function \_settleAuction() internal {  
    IAuctionHouse.Auction memory \_auction \= auction;  
    IBuilderPool.Candidate memory \_topBuilder \= builderPool.getTopCandidate();  
      
    if (\_topBuilder.score \> threshold) {  
        // Human Capital Winner  
        nounsToken.mint(\_topBuilder.address, \_auction.nounId);  
        // refund ETH bidder  
        \_safeTransferETH(\_auction.bidder, \_auction.amount);  
    } else {  
        // Financial Capital Winner  
        address vault \= vaultFactory.deployVault(\_auction.bidder);  
        \_safeTransferETH(vault, \_auction.amount);  
        nounsToken.mint(\_auction.bidder, \_auction.nounId);  
    }  
}

### **NounsDAOLogicV4: Distributed pull logic**

The Governor's execute function must be updated to handle distributed funding. If a proposal requires X amount of ETH, the Governor must iterate through the vaultRegistry to collect the funds.

Solidity

function execute(uint256 proposalId) external payable {  
    Proposal storage proposal \= proposals\[proposalId\];  
    uint256 totalNeeded \= proposal.totalETHRequested;  
      
    for (uint256 i \= 0; i \< activeVaults.length && collected \< totalNeeded; i++) {  
        uint256 pullAmount \= activeVaults\[i\].getAvailablePull();  
        activeVaults\[i\].pullFunds(pullAmount);  
        collected \+= pullAmount;  
    }  
    // Proceed with proposal transaction execution  
}

## **Conclusion**

The v4 protocol transition for Nouns Fork 1 and 2 is a highly ambitious but technically sound project. By leveraging the existing upgradeable proxy infrastructure and the circular administration pattern, the developers can effectively "re-skin" the DAO's logic without losing its historical state. The individualized treasury model offers a novel solution to the problem of central-treasury vulnerability, while the stipend token and dual-capital auctions provide a mechanism to align community incentives and human capital with protocol growth.

The immediate technical priority is a comprehensive storage layout audit of the existing fork proxies to ensure compatibility with the v4 logic. Furthermore, the integration of robust Sybil resistance for the stipend token and an efficient "pull" mechanism for fragmented liquidity are the two primary hurdles for engineering success. With the support of core protocol developers like Elad and the Raid Guild’s Solidity expertise, this upgrade has the potential to set a new standard for decentralized coordination in the Nouns ecosystem. The shift towards individualized Spoke-vaults and human-capital-weighted auctions represents the most significant departure from the original Compound model since the introduction of the Nouns Fork itself, positioning this fork as a vanguard for the next generation of DAO experimentation. Supporting evidence from historical proposals suggests that such multi-step migrations are standard for the protocol, and provided the administrative roles have not been renounced, the lift for Fork 1 and 2 is manageable within the established governance framework.9

#### **Works cited**

1. Nouns DAO V3 upgrade, including Nouns Fork (Will Not Cancel), accessed December 29, 2025, [https://nouns.wtf/vote/356](https://nouns.wtf/vote/356)  
2. Nouns DAO, accessed December 29, 2025, [https://nouns.wtf/](https://nouns.wtf/)  
3. Nouns: A Structure for DAOs \- Amberdata Blog, accessed December 29, 2025, [https://blog.amberdata.io/nouns-a-structure-for-daos](https://blog.amberdata.io/nouns-a-structure-for-daos)  
4. Nouns Will Survive \- Bankless, accessed December 29, 2025, [https://www.bankless.com/read/nouns-fork](https://www.bankless.com/read/nouns-fork)  
5. Nouns DAO fork loses half its treasury in 3 days \- Blockworks, accessed December 29, 2025, [https://blockworks.co/news/nouns-dao-treasury-fork-governance](https://blockworks.co/news/nouns-dao-treasury-fork-governance)  
6. Nouns DAO V2 Upgrade, accessed December 29, 2025, [https://nouns.wtf/vote/152](https://nouns.wtf/vote/152)  
7. code-423n4/2023-07-nounsdao \- GitHub, accessed December 29, 2025, [https://github.com/code-423n4/2023-07-nounsdao](https://github.com/code-423n4/2023-07-nounsdao)  
8. verbsteam/nouns-fork-spec \- GitHub, accessed December 29, 2025, [https://github.com/verbsteam/nouns-fork-spec/blob/main/spec.md](https://github.com/verbsteam/nouns-fork-spec/blob/main/spec.md)  
9. Nouns DAO V3 upgrade, including Nouns Fork, accessed December 29, 2025, [https://nouns.wtf/vote/353](https://nouns.wtf/vote/353)  
10. Nouns Auction House V3 Upgrade: Escrowed Streams \- Nouns DAO, accessed December 29, 2025, [https://nouns.wtf/vote/708](https://nouns.wtf/vote/708)  
11. etherscan.io, accessed December 29, 2025, [https://etherscan.io/address/0x5B8DD9F30425a7e6942c2EcF1D87ACafBeab3073\#writeProxyContract](https://etherscan.io/address/0x5B8DD9F30425a7e6942c2EcF1D87ACafBeab3073#writeProxyContract)  
12. Proxy Contracts \- Etherscan Information Center, accessed December 29, 2025, [https://info.etherscan.com/what-is-proxy-contract/](https://info.etherscan.com/what-is-proxy-contract/)  
13. Verifying an OpenZeppelin proxy contract on etherscan \- Upgrades, accessed December 29, 2025, [https://forum.openzeppelin.com/t/verifying-an-openzeppelin-proxy-contract-on-etherscan/4978](https://forum.openzeppelin.com/t/verifying-an-openzeppelin-proxy-contract-on-etherscan/4978)  
14. Understanding the Absence of Constructors in Solidity Implementation Contracts: A Deep Dive into Upgradeable Smart Contract Patterns | by Kwesili Okafor | Block Magnates, accessed December 29, 2025, [https://blog.blockmagnates.com/understanding-the-absence-of-constructors-in-solidity-implementation-contracts-a-deep-dive-into-ccfe45b9a7f2](https://blog.blockmagnates.com/understanding-the-absence-of-constructors-in-solidity-implementation-contracts-a-deep-dive-into-ccfe45b9a7f2)  
15. Smart Contracts \- VeBetterDAO Docs, accessed December 29, 2025, [https://docs.vebetterdao.org/vebetter/smart-contracts](https://docs.vebetterdao.org/vebetter/smart-contracts)  
16. DAO Treasuries: The road ahead \- Medium, accessed December 29, 2025, [https://medium.com/@SHIFT\_DeFi/dao-treasuries-the-road-ahead-380d23231ca4](https://medium.com/@SHIFT_DeFi/dao-treasuries-the-road-ahead-380d23231ca4)  
17. Nouns Treasury Management \- Nouns DAO, accessed December 29, 2025, [https://nouns.wtf/vote/222](https://nouns.wtf/vote/222)  
18. Nouns Dao | Nouns Proposal Auction House \- Tally.xyz, accessed December 29, 2025, [https://www.tally.xyz/gov/nounsdao/proposal/23](https://www.tally.xyz/gov/nounsdao/proposal/23)  
19. Client Incentives V1 (1/2): DAO logic & Auction House contract upgrades, accessed December 29, 2025, [https://nouns.wtf/vote/532](https://nouns.wtf/vote/532)  
20. (PDF) Fairness in Token Delegation: Mitigating Voting Power Concentration in DAOs, accessed December 29, 2025, [https://www.researchgate.net/publication/396292228\_Fairness\_in\_Token\_Delegation\_Mitigating\_Voting\_Power\_Concentration\_in\_DAOs](https://www.researchgate.net/publication/396292228_Fairness_in_Token_Delegation_Mitigating_Voting_Power_Concentration_in_DAOs)  
21. Fairness in Token Delegation: Mitigating Voting Power Concentration in DAOs \- arXiv, accessed December 29, 2025, [https://arxiv.org/html/2510.05830v1](https://arxiv.org/html/2510.05830v1)  
22. Arbitrum Partial Delegation and Private Voting Solutions Research \- Governance, accessed December 29, 2025, [https://forum.arbitrum.foundation/t/arbitrum-partial-delegation-and-private-voting-solutions-research/26638](https://forum.arbitrum.foundation/t/arbitrum-partial-delegation-and-private-voting-solutions-research/26638)  
23. Circular Ownership Compliance Guide for Financial Institutions \- ComplyFactor, accessed December 29, 2025, [https://complyfactor.com/circular-ownership-compliance-guide-for-financial-institutions/](https://complyfactor.com/circular-ownership-compliance-guide-for-financial-institutions/)  
24. Complex corporate structuring involving circular ownership \- Moody's, accessed December 29, 2025, [https://www.moodys.com/web/en/us/kyc/resources/insights/circular-ownership-and-complex-corporate-structuring.html](https://www.moodys.com/web/en/us/kyc/resources/insights/circular-ownership-and-complex-corporate-structuring.html)  
25. Nouns Dao | Nouns DUNA Bylaws and Formation \- Tally.xyz, accessed December 29, 2025, [https://www.tally.xyz/gov/nounsdao/proposal/727](https://www.tally.xyz/gov/nounsdao/proposal/727)  
26. Public Comment on Amendments to the Wyoming Decentralized Unincorporated Nonprofit Association (DUNA) Law, accessed December 29, 2025, [https://wyoleg.gov/InterimCommittee/2025/S19-202505142025-05-08\_NounsDAOLetterreDUNA.pdf](https://wyoleg.gov/InterimCommittee/2025/S19-202505142025-05-08_NounsDAOLetterreDUNA.pdf)  
27. DAO or Never: Tax Rules for Rewards & Governance Tokens \- Coincub, accessed December 29, 2025, [https://coincub.com/dao-tax-rules/](https://coincub.com/dao-tax-rules/)  
28. Crypto-Bonuses: How blockchain enables innovative compensation models | PALTRON, accessed December 29, 2025, [https://www.paltron.com/insights-en/crypto-bonuses-how-blockchain-enables-innovative-compensation-models](https://www.paltron.com/insights-en/crypto-bonuses-how-blockchain-enables-innovative-compensation-models)  
29. nouns-tech/descriptor-v2/README.md at main \- GitHub, accessed December 29, 2025, [https://github.com/nounsDAO/nouns-tech/blob/main/descriptor-v2/README.md](https://github.com/nounsDAO/nouns-tech/blob/main/descriptor-v2/README.md)  
30. Nouns Builder Protocol \- Nouns DAO, accessed December 29, 2025, [https://nouns.wtf/vote/167](https://nouns.wtf/vote/167)  
31. Forks are good \- jacob, accessed December 29, 2025, [https://jacob.energy/forks-are-good.html](https://jacob.energy/forks-are-good.html)  
32. Nouns to Verbs \- Nouns DAO, accessed December 29, 2025, [https://nouns.wtf/vote/409/history/](https://nouns.wtf/vote/409/history/)