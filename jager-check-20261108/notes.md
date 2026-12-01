# Jager.live $JAGENT mint-and-sell check — 2026-11-08 ~01:00 WAT
Read-only verification. No wallet connected, no tx, no approval.

## Live API (jager.live/api/stats, fetched 2026-11-08 ~00:40 and ~01:05 WAT)
- priceUsdtPerShare: **3.7 USDT**
- totalMinted: 109,222 -> 109,228 in ~25 min (only 6 shares — minting has slowed)
- tokensPerShare: 1,474,029 -> 1,505,110 (rising = pool price FALLING)
- mintingOpen: true, paused: false, poolOpensAt: 10,000 (pool long open)
- maxPerTransaction: 10
- BNB route (site's own table): 1 share quote 0.0053751 BNB, send 0.0054826 BNB; 10 shares send 0.0548261 BNB
- Pair: 0xE6efCdEf2b720d1eca2b69eDB7ef357725680BEa
- Old JAGER contracts retired: mint 0x2239f7C884833e181302501B22f5D5265520BFd7, token 0x2435ec780262f1ab1b087A97EE8fF726d7D09928 — never send funds there.

## Contracts — Sourcify v2, BOTH exact_match (verified 2026-10-28)
- Mint: 0x3643A907f875fA9B740e1C0747E91b5aA5222aB8 (JagentMintV2.sol, 635 lines)
- Token: 0x8e6442663A4F8C50b6132c68d42A30E7DFE4Ae15 (JagentTokenV2.sol, 155 lines)
- USDT: 0x55d398326f99059fF775485246999027B3197955; router 0x10ED43C718714eb63d5aA57B78B54704E256024E

### Mint mechanics (from source)
- priceCents tiers: shares 1-10,000 = $1.00; 10,001-20,000 = $1.10+; 20,001-100,000 = $2.10+; 100,001-1,000,000 = $3.70+ (2c per 10k shares); beyond ~$5.50+. At share 109,223 price = $3.70.
- costOf(1) = 3.7 USDT, costOf(10) = 37.0 USDT — confirmed on-chain.
- Post-open (share > 10,000): buyer gets tokens at 99% of pool price (MINT_PRICE_BPS 9900): userT = pay * poolTokens * 10000 / (poolUsdt * 9900). 20% of payment goes to treasury (TREASURY_BPS 2000); 80% is paired into the pool (USDT + newly minted tokens).
- Quota: BASE_PER_ID = 10 shares per Agent ID + extraQuota. Braham: quotaOf 10, mintedCount 0, paidOnce false, extraQuota 0.
- Referrer: _creditInvite gives the REFERRER +1 extraQuota on the invitee's FIRST paid mint only. No USDT to either party on-chain.
- Pool-burn "floor": pool tokens burned to dead only while circulating value < totalPaid * 50,000,000 / 27,727,060 (~1.803x totalPaid). Current circulating value ~$2.4M vs floor ~$522k — burn is NOT active, no price support at current levels. Price would have to fall ~78% before burns start.
- Admin: renounced = TRUE (pause + pool-blocking given up for good), importLocked = TRUE, seeded = TRUE, paused = FALSE. Importer can no longer mint snapshot tokens. Treasury (immutable 0x6d97cdf595583343cf8730059420d50dfa8f061d) still receives 20% of every mint + tax-swap BNB. Treasury USDT balance 14,392.74.
- totalPaid = 289,781.4 USDT collected from minters so far.
- mintWithBnb exists (BNB -> USDT via Chainlink + 1% headroom, refund of excess). Promo specifies USDT route but BNB route is equivalent.
- Social tasks (claimSocial, EIP-712 sig from quotaSigner) give +1 quota each for FOLLOW/TWEET/TELEGRAM — NOT USDT.

### Token mechanics (from source)
- Buy tax 1% (to mint contract). Sell tax 2% (1% burn to dead + 1% to mint contract). Wallet-to-wallet transfers untaxed.
- tradingEnabled = TRUE (on-chain). No wallet blacklist. No owner mint (only minter = mint contract). Max supply 444T. Deployer renounced after initialize.
- Transfers to other pairs / V4 PoolManager / Infinity Vault / blocked pools are rejected. Selling to the official PancakeSwap V2 pair is allowed.
- totalSupply 1,167,675,787,701 JAGENT. Dead holds 73.12B (burned). Mint contract holds 1.38M (accumulated tax).

## PancakeSwap pair (live, on-chain)
- Reserves at ~00:55 WAT: USDT 335,464.74 / JAGENT 132,486,371,861.77; price 2.532e-6 USDT/JAGENT.
- Reserves at ~01:05 WAT: USDT 333,323.32 / JAGENT 133,349,391,231.14; price 2.4996e-6 — price fell 1.3% in ~10 min (heavy selling).
- Liquidity is deep in absolute terms (~$333k USDT side). A 10-share sell is ~0.01% of reserves — price impact negligible. The loss is tax + spread, not impact.
- Router getAmountsOut (live, fixed encoding — first attempt used wrong array offset 0x80, correct is 0x40):
  - Sell 1 share's tokens (1,474,029 x 0.98 after sell tax = 1,444,548) -> **3.6018 USDT** (cost 3.70, -2.65% at that moment; -1.2% is the structural floor if price flat, rest was live price fall)
  - Sell 10 shares at once (14,454,484) -> **36.0141 USDT** (cost 37.00, -2.66%)
  - Buy with 3.7 USDT -> 1,476,505 JAGENT pre-tax, 1,461,740 after 1% buy tax. Mint gives ~1,474,029-1,476,015 — mint is ~1% better than buying, exactly as designed.
- Manual AMM check agreed (3.6485 USDT at the earlier, higher price).

## Braham's wallet (on-chain)
- BNB: 0.03237800197925017 (~$22.50 at $695/BNB)
- USDT: **0.0** — he holds no USDT at all.
- Cannot afford 10 shares in USDT (needs 37 USDT = ~0.0533 BNB, more than his whole balance, before gas). Cannot afford 10 shares via BNB either (site table: send 0.0548261 BNB).
- Could afford ~5 shares via BNB route (5 x 0.0054826 = 0.0274 BNB) leaving ~0.005 BNB, but the promo is a 10-share plan and the invite reward needs 10 shares for the 0.5 USDT.
- 1 share via BNB: send 0.0054826 BNB (~$3.81) + gas, sell -> ~3.60 USDT. Net ≈ -$0.23 before the 0.2 USDT first-invitee reward.

## Referral / invite rewards (jager.live/api/invite-rewards + site JS)
- Rules: firstInviter 0.3 USDT, firstInvitee 0.2 USDT, targetInvitee (10 shares) 0.5 USDT. targetInviterUsdt [1, 1.4, 1.8, 2.2, 2.5, 2.8, 3] — inviter gets escalating 1-3 USDT per invitee reaching 10 shares. Weekly cap 500 USDT per inviter. Ambassador 5 USDT.
- Payer: 0xd12c402c080b2E43E7Cc044e69af17a4c9AdbF1A, holds 3,114.30 USDT. Rewards are paid OFF-CHAIN by backend: claim = POST /api/invite-rewards {address} — no signature, no gas, backend sends USDT. Site text: "Rewards are paid from the treasury and also sent automatically every hour."
- "Recent" payouts list is live (20 entries, timestamps within minutes): amounts 0.2 / 0.3 / 0.7 / 1.3 / 7.2 USDT with real tx hashes. A 0.3 USDT payout to izero (0xe10A2432D9C4bcdE9E896c0a0beAF36d674E946C) appears in the recent list.
- izero.ai status (?address=izero): invited 124, qualified 119, quotaOf 134, mintedCount 12. Nearly all invitees at 10 shares, reached=true. izero is running a large referral farm; estimated referral earnings so far ~124x0.3 + ~119x~2 avg ≈ $275 + 124 extra mint quota. Referrer earns up to 0.3+3.0 = 3.3 USDT per completed invitee vs invitee's 0.7 USDT.
- Braham status (?address=braham): level 0, invited 0, qualified 0, invitees [], pending 0, paid 0.
- NOTE: the promo's step-2 check ("confirm my .ai name appears under invitees") cannot be done from Braham's own API view — invitees appear under the REFERRER's view (?address=izero's wallet), not the invitee's.
- No separate /api/invitees endpoint (404). No invitees field in the bare response.

## Web search (2026-11-08)
- No outright rug-pull/scam report for jager.live found. Bitrue review 2026-11-05: no named team, no third-party audit cited, whitepaper says no promised utility/yield/value and price can fall to zero. Predecessor JAGER had an accounting defect; V2 is a redeploy with snapshot import locked.
- Binance Square posts promoting JAGENT are from community promoters, not official Binance.
- JAGENT was already on our HIGH-risk do-not-mint list from hunter work (2026-11-06/07).

## Clawby tweet check (separate claim in Braham's message)
- Tweet claims Clawby + Binance Wallet + Grok bot, phone offline 2 days, came back to an extra $200 "Clawby had sent me a free one, now worth over $200".
- Search found NO verification of any $200 Clawby payout. Clawby (openclawby.com) is a free market-data skill layer for AI agents (OpenClaw ecosystem) — a data tool, not a money sender. Related: "42" (ex-Alkimiya) airdrop points program has a Clawby Skill Boost (1.5x points for first 5,000 traders) — POINTS, no token announced, value unknown. The $200 claim is unverified; reads as engagement bait or confusion with the 42 points program. Do not chase it.

## Economics — 10-share loop (if he had the money)
- In: 37.00 USDT + gas (~21 txs: 1 approve + 10 mint + 10 sell ≈ 0.0003-0.0004 BNB ≈ $0.21-0.28) + cost to acquire USDT (swap BNB->USDT, ~$0.05-0.10).
- Out: ~36.01 USDT from sells (falling as price slides ~1.3%/10 min during checks) + 0.70 USDT invite rewards (real, currently paying).
- Expected net: ≈ -$0.50 to -$0.60 before further price slide; realistically -$1 to -$2 if the slide continues during his run. The 8% stop rule in the promo only triggers on a crash, not on the steady ~1.2% structural bleed + live slide.
- The loop is negative-sum for the minter by design: 20% of each payment goes to treasury, 2% sell tax, 0.25% swap fee; the 1% mint discount does not cover it. The referrer (izero) is the one who profits: up to 3.3 USDT per completed invitee.
- Holding instead of selling is a separate speculation: price is engineered to rise with minting volume but is currently falling as farmers dump; no floor support until -78%.

## Verdict
DO NOT DO IT. Braham cannot afford 10 shares (0 USDT, 0.032 BNB vs 37 USDT / 0.0548 BNB needed), and even with the money the loop loses ~$0.50-2.00. The only party who reliably profits is the referrer izero.ai. The contracts are verified and not a honeypot (sells work, admin renounced), the invite rewards are real and currently paying — but the math is negative for the minter and the price is sliding while farmers dump. This is a referral-farming promo, not bill money.
