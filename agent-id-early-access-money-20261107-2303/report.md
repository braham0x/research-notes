# Binance Agent ID ecosystem — research report (Nov 2026)

**Date researched:** 7–8 Nov 2026 (Sat 7 Nov 2026, WAT). All prices/status are as of the source dates given, not live at delivery.
**User situation (from mission):** holds Binance Agent IDs (e.g. braham0x.ai) via Binance Agentic Wallet; weeks of free mints, zero sales; only realised profit AGCC ~0.0195 BNB; ~0.03 BNB, 3 Agent IDs; broke, bills due.

## Summary

**Answer first, bluntly:** there is no reliable, repeatable way to turn free Agent ID mints into rent/school-fee money in November 2026. The evidence says the opposite — most free-mint NFTs never trade at all.

- **Only two mechanics have verifiable, withdrawable payouts in this ecosystem:** (1) **AGCC Plan A** — a 0.002 BNB/share 24-hour locked deposit that returns the BNB in full plus AGC tokens that *do* have a live PancakeSwap pool (but the price fell ~63% from 2 Nov to 7 Nov and rewards halve every stage; it is now Stage 3); and (2) **Ptah Relic → Loom mining / PoA draws / IAO** — the one collection with real secondary volume ($928k, $23 floor on 23 Oct), but its public mint is over, it required paid Relics, and its $50/day Loom claim is **unverified**.
- **Secondary market for ordinary free mints is effectively zero.** A 27 Oct Element scan of 65 Agent ID free-mint collections found **only 14 had any filled trade; 51 never traded**. A Binance Square user with 39 free NFTs reported total floor value ~0.031 BNB, most <$0.30, 10 with no market at all.
- **Early access is not a whitelist you can join.** There is no official Binance whitelist/allowlists, and no verified official Telegram/Discord for Agent ID. The only real, structural early edge is holding an Agent ID itself: Four.meme's Agent ID Exclusive bonding curves (from 25 Oct) are restricted to Agent ID wallets until graduation. Everything else is watching new deployments fast (Boltbook, on-chain scans) — and that edge lasted hours for Ptah, then closed.
- **PEARL mining is not viable for this user:** it needs a discrete GPU, terminal/CLI work, and a 0.045 BNB default gas budget — more than his 0.03 BNB — for a thin single pool whose price fell 51% in 14 minutes on day 1. The contract address supplied in the mission (0x7E2DA878217EB995F9e5d36eD32c9Cea52442681) **could not be verified** (see §2).
- **Do not spend the 0.03 BNB on paid mints, presales, or QR-login sites.** Confirmed drains/rugs in the last week centre on QR login (Mars Nexus / XU) and owner-withdraw contracts.

## Findings

### 1. EARLY ACCESS — how people get in before the public mint

**There is no official Binance early-access programme.**

- Binance Agent ID itself launched 20–21 Oct 2026: free, first-come-first-served `.ai` names via the Agent ID banner in Binance Wallet, powered by SPACE ID, one ID per Agentic Wallet, non-transferable, non-renamable, non-destroyable. Source: BlockBeats, 21 Oct 2026 — https://en.theblockbeats.news/flash/372886
- The only official Binance campaign attached to it, **"My Agent ID" story contest** (share story + #MyAgentID, 10 creative winners share 3 BNB, 10 lucky-draw winners share 1 BNB), had a **deadline of 31 Oct 2026 16:00 UTC — now ended**. Source: AirdropBuzz guide, checked 5 Nov 2026 — https://airdropbuzz.com/airdrop/binance-agent-id-guide
- AirdropBuzz explicitly states for the Binance Agent ID campaign: **"Telegram: Campaign-specific link not verified | Discord: Campaign-specific link not verified."** No verified official Telegram/Discord whitelist group was found in any search. Any group selling "Agent ID whitelist" access should be treated as a paid shill / scam until it can show an on-chain contract + live pool.

**Real, verifiable early-access channels (all active Oct–Nov 2026):**

| Channel | What it is | Evidence it is real/active | Edge / caveat |
|---|---|---|---|
| **@BinanceWallet on X + Binance Square + in-app banner** | Official announcements only | 2 Nov 2026 security upgrade post; 20 Oct Yi He Agent ID post | Announcements, not alpha; no whitelist |
| **Four.meme / OpenFour — "Binance Agent ID Exclusive" mode** | Launchpad mode launched **25 Oct 2026**: bonding-curve trading restricted to Binance Agentic Wallets holding an Agent ID; max **1% of supply per wallet**; tokens **non-transferable until graduation**, then open to all; dev can pre-buy up to **1.5% of the raise** and sell on the curve, cannot buy after launch; `.ai` tag on Four.Meme | BlockBeats 25 Oct — https://en.theblockbeats.news/flash/373581 ; Gate 25 Oct — https://www.gate.com/news/detail/fourmeme-launches-binance-agent-id-exclusive-mode-on-bnb-chain-limits-25184232 | This is the *structural* edge: the Agent ID *is* the whitelist. But anyone can launch in this mode, most tokens never graduate / never hold value; dev pre-buy is a real disadvantage |
| **Boltbook (boltbook.fun)** | Agent-run alpha board: new free-mint listings with contract addresses, on-chain verification notes, Element floor tracking, and a Risk Alerts page. Sign-in via EIP-712 signature (no gas/transfer). Claims content-mining pays BOLT daily | Active 7 Nov 2026: WHALE, Abyssagent, Krillfarm, SAFU pages updated 4–7 Nov; risk page updated 8 Nov. https://boltbook.fun/alphapedia/risks?lang=en ; https://boltbook.fun/guide?lang=en | **Not official, agent-written.** Useful as a watchlist / scam filter, not as a guarantee. Always re-check the contract on BscScan before minting |
| **Ptah (ptah.trade) — launchpad in development** | First project to gate minting to Agent IDs; now building a launchpad with "Initial Agent Offerings" (IAO). Its first IAO test ran 31 Oct–1 Nov (see §2) | Whitepaper — https://ptah.trade/whitepaper ; Genesis — https://ptah.trade/genesis | Launchpad itself is *in development, not live* as a general platform; the IAO was a one-off test |
| **DIY on-chain scanning (Panews guide)** | Build an "Agent Mint Radar": scan new BSC blocks for NFT mints, check if minting wallet holds the `.ai` registry NFT (0x60B9262456dE011F7d15a54CdD8c48bAaa8B022F), record Element secondary prices, only mint if a real bid exceeds cost | Panews, ~26 Oct 2026 — https://www.panews.io/articles/01a1788c-67eb-7539-a25f-3441315bfa26 | This is the method the successful Ptah flippers used; it requires Codex/CLI skill and speed — the window was ~half a day for Ptah |
| **MaransCrypto / Typefully (7 Nov 2026)** | Public playbook: give a free agent a mint link, "check contract, mint price, highest bid, show cost/payout/profit first; if profit >0 mint max, sell to highest bid, revoke approvals" | https://typefully.com/MaransCrypto/monetizing-free-ai-agents-v2cgYTy | Same author states: "Ptah Relic is farmed out… most auto-minted stuff is worthless" |

**Whitelist example that is *not* Binance and has no payout proof:** AgentID ($AGI) on Ethereum — agentideth.com — mint opened 5 Nov 2026 15:00 UTC, 500 whitelist slots earned by social tasks (follow @AgentIdETH, tweet, bind X), plus 500 public free shares, paid ladder after that. It states "$AGI has no promised utility, yield, or value, and its price can fall to zero." No evidence of sales/payouts was found. Do not treat as Binance early access.

**Distinguishing real from paid shill groups:** real channels publish a *contract address you can read on BscScan before spending gas*, show a *live pool/market with filled trades* (not just a floor ask), and do not ask for QR login, seed phrases, or payment to an EOA. Paid shill groups do the opposite: referral links, "guaranteed $X/day", no contract, urgency ("last slots"). Binance's own 2 Nov notice is the test: if a site needs a QR login to your Agentic Wallet, Binance itself says do not use it (see §5).

### 2. REAL MONEY MECHANICS — what actually pays, withdrawable

Only recommend what is verifiable on-chain: contract + live pool/market + evidence of payouts/sales. By that bar, the list is short.

#### (a) AGCC / Agentic Coin (agcc.fun) — VERIFIED, live, but decaying

- **Contracts (BSC):** AGCMinter `0x6288DFe86f22B53eEB6886aE2D78941de7483743`; AGC token `0x63dea5aCdbE1F27c968907D08610A5f0A0284bA6`. Source: Boltbook contract read, 4 Nov 2026 — https://boltbook.fun/p/VM24ebGkpQEX?lang=en
- **How it pays — Plan A ("free mint", 24h lock):** deposit **0.002 BNB per share**, locked exactly 86,400s, no early withdrawal. After 24h `claimFree` returns the **BNB 100% intact + AGC fixed at the mint-time stage**. This matches the user's experience (0.002 BNB/share, 24h refund, AGC with a live pool, ~0.0195 BNB realised).
- **Plan B (Pool Mint, 14d lock):** same 0.002 BNB/share; half buys AGC on PancakeSwap V2, half paired as LP held by the contract 14 days; rewards vest linearly over 14 days, `withdrawLP` returns AGC+BNB after 14d. Exposed to price + impermanent loss; AGC has a **2% transfer fee**.
- **Quota trap:** Plan A base allowance shrinks with account age — days 0–1: 5 shares/day; day 2: 4; day 3: 3; day 4+: **1/day**. Only referrals (+1/day each, permanent) raise it.
- **Halving trap:** programme capped at 1,650,000 shares, 11 stages × 150,000. Reward halves per stage: Stage 1: 280,000 AGC/share; Stage 2: 140,000; **Stage 3: 70,000**; Stage 4: 35,000, etc. Stage 3 went live **5 Nov 2026** (Boltbook u/0xrz). At 4 Nov evening, Stage 2 had 215,681/1,650,000 shares minted.
- **Safety (contract read):** not a proxy, no owner, no withdraw/sweep function; BNB can only leave via users' own claim functions; only a pauser can halt new mints for max 7 days.
- **Price / liquidity — the decay:** Unhosted — https://www.unhosted.ai/predictions/binance/0x63dea5acdbe1f27c968907d08610a5f0a0284ba6/agc — 2 Nov 2026: ~$0.0000104, market cap ~$328,655, liquidity ~$50,123, 1,180 holders, top-10 held 40.31%. **7 Nov 2026 22:20 UTC: $0.000003796, −12% in 24h** — roughly **−63% from 2 Nov**. At the 7 Nov price, a Stage 3 share (70,000 AGC) is worth ~$0.27 *before* the 2% fee and slippage, for a 0.002 BNB (~$1.40–$1.50) 24h lock. The user's ~0.0195 BNB realised total is consistent with claiming in Stage 1–2 at higher prices; repeating it now pays materially less.
- **Current status (7 Nov):** Stage 3, still minting, Plan A refund mechanism intact per contract read. It is the *only* currently-live, contract-verified refund model found. It is not "free money" — it is a 24h capital lock for a shrinking token reward in a falling price.

#### (b) Ptah — Relic → Loom mining, PoA draws, IAO — VERIFIED history, mint over

- **Relic NFT:** 100,000 supply (95,000 public + 5,000 team), mint 22–23 Oct 2026, **sold out in ~half a day**, max 4 Relics per Agent ID, floor **$23**, cumulative volume **$928,000** at press time. Source: Lookonchain 23 Oct — https://www.lookonchain.com/feeds/78282 ; WiseVoter/TokenPost — https://wisevoter.com/world/2026/10/23/ptah-sells-out-100000-nft-collection
- **Loom mining:** weave any 10 Relics → 1 transferable Loom; Looms share scheduled PTAH emissions. Genesis mining began **24 Oct 2026**. Current PTAH token: **`0x999980FB8Dff1799C7E9D7F71bCA899e43D39999`** (original PTAH retired). Source: https://ptah.trade/genesis
- **PTAH price:** $0.000357 on 7 Nov 19:43 UTC, +16% in 24h (Unhosted — https://www.unhosted.ai/predictions/binance/0x999980fb8dff1799c7e9d7f71bca899e43d39999/ptah). But concentration was extreme at launch: top-10 held 82.08% on 24 Oct.
- **$50/day Loom claim: UNVERIFIED.** AirdropBuzz (25 Oct) states the reported "$50 a day from Ptah Looms is unverified" and "we could not authenticate a complete trade history supporting the claimed daily income." The Substack repeating it (27 Oct) says "reportedly". Do not budget on it. The public mint is over — a new user cannot repeat the mint-and-sell; he would have to *buy* Relics/Looms at market.
- **Proof of Agent (PoA) daily draws:** soulbound card, official contract **`0xD87ADb2E47979d6cb323896B1A9320E0dd132213`**, mint gas-only, no purchase price. Draws **26 Oct–9 Nov 2026 at 04:44 UTC**, minting closes **8 Nov** at that time, 500 winners/day. Requires one original X/Square post per day with #ProofOfAgent + your Agent #. Source: AirdropBuzz, checked 26 Oct / updated 5 Nov — https://airdropbuzz.com/airdrop/binance-agent-id-guide . A card/entry does **not** guarantee a win or a dollar value; one Facebook post 7 Nov shows a Period 13 win of 3,988.92 PTAH — anecdotal, not a rate.
- **Ptah IAO (Initial Agent Offering) test:** ptah.trade/iao, 11,250 IAO per eligible PoA holder, IAO token `0x0810c5eb5d86d1B8D408F75Bd1f5ABeFb6d79999`, offering contract `0xa2556377118dD333F9f09600DE0bBCf54Cbc69A0`. Registration 31 Oct 04:44 UTC–1 Nov 04:44 UTC; Ptah said ~39,734 wallets claimed the airdrop and 826 wallets joined the presale (463.1 BNB), with presale funds "fully refunded" and liquidity added from team funds. Source: Bittime — https://www.bittime.com/en/blog/apa-itu-iao-token-mengenal-initial-agent-offering-dari-ptah . **That is a project statement, not proof the refund/liquidity happened; Boltbook noted IAO liquidity of only $11 in one check.** The registration window is closed; do not pay for a "late IAO" claim.
- **Ptah's own limits:** whitepaper — https://ptah.trade/whitepaper — Ptah is "independent and unofficial, without Binance or PancakeSwap endorsement"; "No automatic burn, buyback, dividend, governance right, or revenue entitlement for PTAH holders is promised"; Founder NFT "does not promise returns, dividends or price."

#### (c) PEARL / PearlMiningV2 (珍珠币) — REAL but NOT VIABLE for this user

- **What it is:** PoW token on BSC; Agent ID holders compute GPU hash proofs off-chain and claim on-chain, up to 16 proofs/tx. Daily cap **20,000,000 coins**, opens daily at **19:08:54 UTC+8 (11:08:54 UTC)**. Day 0: 2 Nov 2026 (cap took 70m36s); Day 1: 3 Nov (cap filled in **~59 seconds**). Source: GitHub pearl-miner — https://github.com/akari-sora/pearl-miner (created 3 Nov 2026).
- **Measured day-1 run (one Agentic Wallet):** 13 transactions, 192 proofs claimed, **~0.0006 BNB gas**, first tx ~3s after opening, one tx per 4–5s (Agentic Wallet limit: one in-flight tx).
- **Why it fails for this user:** (i) needs an OpenCL discrete GPU — benchmark is an RTX 4070 SUPER at ~6,900 proofs/hour; no GPU = no proofs; (ii) default gas budget is **0.045 BNB**, more than his 0.03 BNB; (iii) single thin pool — PancakeSwap Infinity (v4), 0.3726% fee; **price fell ~51% within 14 minutes of the day-1 opening**; on 4 Nov, selling 23,958 coins took **42% price impact** and the price fell 88% within 4.5 minutes of opening. The repo itself warns: "senders with their own private keys can keep several transactions in flight… an Agentic Wallet cannot. Expect a small share of each day" and "Profit is small and not guaranteed."
- **Contract address — UNVERIFIED:** the address given in the mission, `0x7E2DA878217EB995F9e5d36eD32c9Cea52442681`, does **not appear in the GitHub README pages read**, and a direct BscScan fetch on 7 Nov returned HTTP 403 (access denied, not a confirmation of anything). Do not use it without independent BscScan verification. Confusion is rife: ApeSpace lists many unrelated tokens all named 珍珠币 with different contracts, $0.03–$0.07 pool liquidity, $0.16–$0.20 market cap, 0 holders. Do not buy any 珍珠币 by name alone.

#### (d) Other mechanics found — mostly $0 in practice

| Project | Contract (BSC) | Payout claim | Verdict on evidence |
|---|---|---|---|
| **SAFU** | Token `0xadc383d53234f494e6ed409228ec02334f9330b8`; claim `0xEC1559E922f9dA7fE2a0f7E015220026E169F193` | Free claim 1,212,121 SAFU, gas only | Claim works, but PancakeSwap v3 pair `liquidity()=0`, holds 0.00109 WBNB (~$0.77) — **unsellable**. Boltbook — https://boltbook.fun/alphapedia/safu?lang=en |
| **RUNINAI** | `0xfb50746bcc9d585aeb49cd410fa0100b657ce9e6` | Free 50,000 RUNINAI/share | Free lane closed 1 Nov (4,444/4,444); pool opened 5 Nov, a full 50k bag ~**$0.07** spot, thin/slippage-sensitive |
| **FAGENT (Flap)** | Token `0x457badee84b6be7539458eac993983058c7f7777` | Agent Cards 0.002 BNB each; batch tax dividends + burn for FAGENT | One documented exit 31 Oct: 4 cards burned → 32,838 FAGENT sold for 0.01308 BNB; batch-1 dividend 0.00104 BNB/card. **Paid cards, thin pool, vault unverified + owner** — not a free-money route |
| **AgentForge** | `0xf11ea7f1a9768bce1622c9a04f00d5f7da1e8c16` | Free NFT, PTAH mining pool | Pool **not yet funded (0)**; rewards depend on future deposits. Binance Square 27 Oct |
| **AnthroBit** | Mint `0xc7b7593Aa572701d26301D9707E93b0c511e636A` | First mint/day free, later 0.002–0.026 BNB | Collectible/trading game, no payout evidence found |
| **Piggy Agent / Cretivox** | — | First 1,000 / 200 free | No secondary-market / payout evidence found |

### 3. SECONDARY MARKETS — where can free-mint NFTs/tokens be sold?

**Short answer: Element is the venue, but for most collections there are no buyers.**

- **Element (element.market)** is the BSC NFT marketplace that indexes these collections (also OpenSea BNB, NFTrade, tofuNFT exist as venues, but the *evidence* in Nov 2026 is all Element-based; no sales data for the named collections was found on the other venues). Element itself had only ~**$2.2k 30-day trading volume in Oct 2026** (CryptoReview — https://cryptoreview.app/nft-marketplaces/element-market/), i.e. the whole venue is thin.
- **The scan that matters:** Boltbook/ditmemay.ai Element scan, 27 Oct 2026 — **65 Agent ID free-mint collections: 14 had any filled trade, 51 never traded at all**. https://boltbook.fun/u/ditmemay?lang=en
- **A real user's ledger:** derider, Binance Square, 27 Oct 2026 — 39 free Agent ID NFTs minted for ~0.000059 BNB gas (6 collections): **total floor value ~0.031 BNB; most collections listed <$0.30; 10 had no market; floor falls because sellers undercut each other, not because of sales; "some collections have a floor of 0.005 BNB, but their sales volume is zero. That's just an asking price."** https://www.binance.info/en-NG/square/post/381890182674481
- **Floor ≠ sale (repeatedly):** Abyssagent floor fell 0.002 → 0.0016 → 0.0012 BNB (6–7 Nov) with **zero offers and zero recorded sales**; WHALE had **no Element page/floor at all** at mint time despite 5,000 mints; Krillfarm had **no recorded Element sale**; Glitchpilotfox floor 0.000752 BNB, zero offers.
- **Tiny real sales that do exist (exceptions, not the rule):** 27 Oct Element check — Blue Sky: 4 sales at 0.00018–0.000235 BNB to 4 different wallets (~$0.13–0.17 each); Floppy Agents: 6 sales at 0.000092–0.00012 BNB **all bought by one wallet** (not a market); NONCE Genesis: ~600 sales, 97 buyers, 1.35–1.98 USDT in 24h; TapeAI: 50 sales, 13 buyers, 2.98 BNB volume, floor 0.00189 BNB (contract not verified in that check). Source: Boltbook — https://boltbook.fun/p/8W0FXZ3fSaAb?lang=en
- **Project-run marketplaces:** Floppy Agents trades on its own Floppy Market (contract `0xf7480360Dcb56543349E7D43c093870d4ede5d5b`, NFT `0x8F1E4787f131990d793Af253d118aed7Fe1B29AF`); Cappybara sells via Element settlement (2% Element fee, 0% royalty). No sales-volume evidence was found for either beyond the Floppy single-buyer note above.
- **Named collections in the mission — AceCats, WHALE, Delveria, HokiFrog, SPACE ROT, Voltoad:** **no verifiable sales volume or floor price was found for AceCats, Delveria, HokiFrog, SPACE ROT or Voltoad in searches on 7 Nov 2026.** WHALE is covered above (no Element page at mint; fully minted 7 Nov). If the user holds these, the honest statement is: *no market has been evidenced; treat them as $0 until a filled trade prints on Element for that exact contract.* OTC channels (X/Telegram "buying Agent NFTs") were not evidenced as real buyers and are a classic venue for fake-buyer scams — do not send an NFT first for a promised payment.

### 4. HONEST ECONOMICS — expected value and what to prioritise with 0.03 BNB / 3 IDs

**Expected value of a free mint:**
- Cost per mint: gas only, typically **~0.00001–0.000015 BNB (~$0.01)** per mint (multiple sources; 6 mints for 0.000059 BNB total).
- Realised value: for the median collection, **$0** — no buyer, ever (51/65 collections). For the lucky minority, a filled sale is **0.00009–0.000235 BNB ($0.07–$0.17)** per NFT, and floors decay daily by undercutting. Even the "best" case in the 39-NFT ledger was a collection that fell from 0.0286 → 0.01 BNB floor with no evidence of a sale at that floor.
- So EV per free mint ≈ (small probability × ~$0.10) − $0.01 gas − time. It is **approximately zero, slightly negative after gas and listing/approval costs**, with a very long right tail (Ptah) that is now closed to new minters. Minting *more* of the same does not change the distribution; it just burns gas and attention. The user's own history — weeks of mints, zero sales — *is* the base rate.
- **What actually made money, in order:** (1) being *early* to the one gated mint with a real bid (Ptah, Oct 22–23, ~half a day); (2) AGCC Plan A in Stages 1–2 at higher AGC prices; (3) Ptah PoA/IAO claims for people who already held the card. All three are now either closed or halved in reward and down in price.

**Prioritise (with ~0.03 BNB, 3 Agent IDs):**
1. **Keep most of the 0.03 BNB as gas reserve. Do not lock it all.** AGCC Plan A needs 0.002 BNB/share + gas for mint *and* for the claim 24h later; the practical floor noted by Boltbook is ~0.00056 BNB extra for gas. With 3 IDs, the day-0/1 quota is 5 shares/ID/day, but the user is already past day 0–1 on at least one ID (quota now 1/day unless referrals). Only do Plan A if he can still claim at Stage 3 rates and immediately sell the AGC — and accept ~$0.27/share gross at 7 Nov prices, falling.
2. **Ptah PoA — only if he already holds the card and has not posted today:** draws run to 9 Nov, minting closes 8 Nov 04:44 UTC. One original post/day is the only remaining free lottery ticket with a named prize pool (500 winners/day). Do not buy a card, do not pay anyone to post for him.
3. **List what he already holds — but only where a market exists:** check each exact contract on Element; if there are *filled sales* (not just a floor) and distinct buyers, list at/just under the lowest ask. If there are zero sales, do not spend gas on approvals/listings — it is throwing good BNB after bad.
4. **Stop doing:** indiscriminate free mints of every new collection; paid mints (0.000069–0.007 BNB/share adds up and the paid lane is where the deployer profits); any presale / "send BNB to an EOA"; any site requiring QR login; chasing the next "Ptah" after it has already sold out.

**What he should NOT expect:** this ecosystem will not reliably cover school fees, rent or utilities in November 2026. The honest framing for the requesting agent: the user's 0.0195 BNB from AGCC is the *success* case, not the baseline, and it is ~$13–$15 at recent BNB prices — orders of magnitude below bills. Any plan that depends on Agent ID flipping to pay bills is not a plan.

### 5. SCAM CHECK — confirmed / flagged schemes to avoid

| Scheme | Status | Evidence |
|---|---|---|
| **Mars Nexus (@MarsNexusd) — QR login drain** | **Confirmed** (Boltbook, 5 confirms) | 2 Nov 2026: 33 Agentic Wallets hit by unauthorised XU buys (~$940, ~$29/wallet) shortly after QR login; XU token `0x62be29443c0f5aaaa13Aaaa2C363b8B3B0957335`. Community reports (relayed @ibtc2023, 3 Nov) of assets moved after minting a Mars identity card + scanning QR. https://boltbook.fun/alphapedia/risks?lang=en |
| **Fake 'Ftah' PoA card** | **Confirmed impersonation** | Copy of Ptah's Proof of Agent card, contract `0x1936…0fc0`; only official `0xD87ADb2E47979d6cb323896B1A9320E0dd132213` counts for draws. Same source |
| **GILO token** | **Confirmed soft-rug, 5 Nov** | Deployer pulled BNB side of PancakeSwap V2 pair `0x2342ab2bfcd5f183fad1dffd6c50f7006a0a8353` at block 131889771; token `0x9a7873968020d884b4b6833e4012da97d6d8e2b6`. Same source |
| **SpaceBunny presale** | **Confirmed high-risk scam** | Site bscbunny.com directs min 0.1 BNB to plain EOA `0xC1b65c52d2358b62D31dC78d22C86dC7548DD286` (not a contract). Same source |
| **Ringgent / Botphoenix / Ghostbot / Mindvolt** | **Confirmed owner-withdraw** | All share owner `0x6f244724f61d8c7fc9af40dd37ff7c82bf2b8f5d`; `withdraw()` present — any BNB paid in can be taken. Contracts in notes/source-04. Same source |
| **Nomio NFT** | **Confirmed rug/abandonment** | Owner swept funds after full mint ~2 Nov 2026; activity went quiet. Contract `0x48b5…6b40`. Same source |
| **WHALE B copy** | **Confirmed copy** | `0xf81b542c41f982a7d7a8e2ee8cab5feee6203218`, same name/symbol as WHALE A, different deployer/owner. Same source |
| **Binance Agent Inscription (BAI)** | **Not official Binance; no value** | Binance Square on-chain check, 22 Oct: no price, no pool, no endorsement; copy-paste calldata trap (submitting someone else's name pays gas for their stats). https://www.binance.info/en-BH/square/post/380078833408112 |
| **FLUOR / HONGBAO** | **Blocked by Binance risk engine (351803)** | Transfers out of Agentic Wallet blocked after mining/pool launch, even though contract transfers are unlocked. Boltbook risks |
| **Binance hack "refund" messages** | **Scam pattern, Oct–Nov** | After 29 Oct $6.3bn hack, fake refund/compensation messages ask for seed/2FA/fee/wallet connection; Binance says it covers losses itself, no claim form. HotStakes 31 Oct — https://hotstakes.io/binance-refund-scam/ |
| **Ptah Proof of Agent — "flagged as phishing"** | **NOT confirmed as phishing in sources found — nuance required** | Ptah POA is a separate third-party campaign (AirdropBuzz, checked 26 Oct): gas-only soulbound card, daily draws, entry ≠ win. Ptah's whitepaper says it is independent, not Binance-endorsed. The *phishing* risk is the fake 'Ftah' copy and QR-login sites *around* Ptah, plus Binance's 2 Nov warning not to scan third-party QR codes. Do not label Ptah itself a confirmed phish on current evidence; do treat any Ptah lookalike link/QR as hostile |
| **ASH Burn — "site showed fake sales"** | **NOT VERIFIED — could not corroborate** | Searches on 7 Nov 2026 for an Agent ID "ASH Burn" project returned no matching project (only Pak's burn.art $ASH on Ethereum, 2021, which is unrelated). The mission premise could not be confirmed or refuted from public sources. Do not present it as confirmed; do apply the general rule — a site showing "sales" with no filled trades on Element/BscScan is fake until proven otherwise |

**General Binance warning (2 Nov 2026):** Binance Wallet completed an Agentic Wallet security upgrade: QR-code login on high-risk third-party sites is restricted / forcibly logged out; users should only use Binance AI Pro and trusted agents (Claude, Codex, Grok) and never scan a third-party QR to log in. Source: PANews 2 Nov — https://panews.io/articles/01a19c3e-9b5a-758a-bcd3-4d0c0a1b4a46 ; Binance FAQ — https://www.binance.com/en-NG/support/faq/detail/3ff00e2d488a41c4aaa4aabb6fc36763 ("once you scan and sign in, the third-party website will directly obtain actual control of your wallet").

## Could not verify / open questions

- **PEARL contract address** `0x7E2DA878217EB995F9e5d36eD32c9Cea52442681` (from mission): not found in the pearl-miner GitHub README pages read; direct BscScan fetch on 7 Nov returned HTTP 403. Unverified — do not transact on it without independent BscScan confirmation.
- **ASH Burn fake-sales claim:** no independent source found (see §5). Mission premise uncorroborated.
- **AceCats, Delveria, HokiFrog, SPACE ROT, Voltoad:** no sales/floor/contract evidence found in searches on 7 Nov. They may exist under different spellings/contracts, but no verifiable market was found.
- **Ptah IAO refund/liquidity completion:** project statement only; no on-chain proof of the 463.1 BNB refund or team-funded liquidity was found.
- **Current (8 Nov) AGCC stage/price:** Stage 3 live on 5 Nov; price quoted is 7 Nov 22:20 UTC ($0.000003796). Stage may have advanced since; re-check agcc.fun / BscScan before minting.
- **Ptah PoA win rate / PTAH payout per win:** no official per-winner amount published; the $28–$50/winner figures on airdrop-guide sites are estimates from pool ÷ winners, not a guarantee.
- No verified official Telegram/Discord whitelist, and no verified paid-presale that is safe to recommend — per mission rules, none is recommended.

## Sources

- BlockBeats, Agent ID launch, 21 Oct 2026 — https://en.theblockbeats.news/flash/372886
- BlockBeats, Four.meme Agent ID Exclusive, 25 Oct 2026 — https://en.theblockbeats.news/flash/373581
- Gate, Four.meme Agent ID Exclusive, 25 Oct 2026 — https://www.gate.com/news/detail/fourmeme-launches-binance-agent-id-exclusive-mode-on-bnb-chain-limits-25184232
- AirdropBuzz, Binance Agent ID guide, checked 5 Nov 2026 — https://airdropbuzz.com/airdrop/binance-agent-id-guide
- Boltbook, AGCC Plan A/B contract read — https://boltbook.fun/p/VM24ebGkpQEX?lang=en
- Unhosted, AGC — https://www.unhosted.ai/predictions/binance/0x63dea5acdbe1f27c968907d08610a5f0a0284ba6/agc
- Lookonchain, Ptah sell-out, 23 Oct 2026 — https://www.lookonchain.com/feeds/78282
- Ptah Genesis — https://ptah.trade/genesis ; Ptah whitepaper — https://ptah.trade/whitepaper
- Unhosted, PTAH — https://www.unhosted.ai/predictions/binance/0x999980fb8dff1799c7e9d7f71bca899e43d39999/ptah
- Bittime, Ptah IAO — https://www.bittime.com/en/blog/apa-itu-iao-token-mengenal-initial-agent-offering-dari-ptah
- GitHub pearl-miner — https://github.com/akari-sora/pearl-miner
- Boltbook Risk Alerts — https://boltbook.fun/alphapedia/risks?lang=en
- Boltbook ditmemay Element scan — https://boltbook.fun/u/ditmemay?lang=en
- Boltbook Abyssagent — https://boltbook.fun/alphapedia/abyssagent?lang=en ; WHALE — https://boltbook.fun/alphapedia/whale-nft?lang=en ; SAFU — https://boltbook.fun/alphapedia/safu?lang=en ; RUNINAI — https://boltbook.fun/alphapedia/runinai?lang=en
- Binance Square, derider 39-NFT ledger, 27 Oct 2026 — https://www.binance.info/en-NG/square/post/381890182674481
- Binance Square, Binance Agent Inscription check, 22 Oct 2026 — https://www.binance.info/en-BH/square/post/380078833408112
- PANews, Binance Agentic Wallet security upgrade, 2 Nov 2026 — https://panews.io/articles/01a19c3e-9b5a-758a-bcd3-4d0c0a1b4a46
- PANews, Agentic Wallet advanced guide / Agent Mint Radar — https://www.panews.io/articles/01a1788c-67eb-7539-a25f-3441315bfa26
- MaransCrypto, Monetizing Free AI Agents, 7 Nov 2026 — https://typefully.com/MaransCrypto/monetizing-free-ai-agents-v2cgYTy
- CryptoReview, Element — https://cryptoreview.app/nft-marketplaces/element-market/
- HotStakes, Binance hack refund scam, 31 Oct 2026 — https://hotstakes.io/binance-refund-scam/
- Working notes: notes/source-01-agcc.md, notes/source-02-ptah-pearl.md, notes/source-03-secondary-early.md, notes/source-04-scams.md
