# Stills · Miorail

> **Stills: spend without selling.** Borrow USDC against your tokenized stocks, bitcoin, ether and gold on Base, keep them, and sign every step in your own wallet.

![Stills: spend without selling](artifacts/interface/public/og-stills.png)

- **Try it:** [miorail.xyz](https://miorail.xyz) · [Stocks Maxxing overview](https://miorail.xyz/stocksmaxxing) · [Public metrics](https://miorail.xyz/metrics). Check any Base wallet without signing in: `https://miorail.xyz/w/<address or name>`.
- **Live on Base mainnet** (`8453`). Loans live directly in **Aave V4** and **Morpho Blue**, recorded under your own wallet — Stills deploys no lending, vault, or proxy contracts and never holds your collateral or borrowed USDC. Every Stills transaction carries ERC-8021 Builder Code `bc_z2uuo4dt` ([Builder Circle 30d](https://builder-circle.xyz/app/bc_z2uuo4dt?window=30d)).
- **Verified Stills contracts on Base:** [`StillAgents.sol`](contracts/src/StillAgents.sol) (soulbound Agent NFT), [`StillGifts.sol`](contracts/src/StillGifts.sol) (project-funded tokenized-stock claims, Interest Back and Season 1 prizes), and [`StillCheckIn.sol`](contracts/src/StillCheckIn.sol) (ownerless daily onchain check-in) — all three **exact matches** on Sourcify; see [Stills contracts on Base](#stills-contracts-on-base).
- **Read the rules first:** [Loan safety](https://miorail.xyz/safety) · the terms as JSON: [`/api/public/still/terms`](https://miorail.xyz/api/public/still/terms)
- **For assistants & agents:** `https://miorail.xyz/mcp/still` (read-only MCP, no sign-in) · [`/api/x402/intelligence/v1/still/loan-quote`](https://miorail.xyz/api/x402/intelligence/v1/catalog) (x402 paid loan-quote API, `0.002 USDC` on Base)
- **Licence:** [all rights reserved](LICENSE): no copying or reuse without written permission; only the [2026-12-09 snapshot](https://github.com/mioku50/miorail/tree/96b3d0bc9293dc81e5d41cb43dba37ef80e7636f) stays [AGPL-3.0-only](LICENSE-AGPL-3.0) · **Security bugs:** report them privately, as [SECURITY.md](SECURITY.md) says, never as a public issue

**Public snapshot.** This repository contains released Stills source, verified contracts, and documentation. Current development takes place in a private repository.

Offered only in eligible jurisdictions: not to US persons, and not in the United States, Cuba, Iran, North Korea, Syria, Crimea or the so-called Donetsk and Luhansk People's Republics. A loan creates debt, and its collateral can be liquidated.

## What Stills does

Stills turns what a Base wallet holds into a USDC credit line, without selling it.

| Collateral | Where the loan lives |
| --- | --- |
| Coinbase tokenized stocks: AAPLc, AMZNc, GOOGLc, METAc, MSFTc, NVDAc, SPCXc, TSLAc | Aave V4, the Coinbase Stocks spoke |
| cbBTC | Morpho Blue, cbBTC/USDC |
| WETH, or native ETH wrapped in the same transaction | Morpho Blue, WETH/USDC |
| PAXG, Paxos's gold token | Morpho Blue, PAXG/USDC, priced by Chainlink XAU/USD |

```text
your wallet ── signs ──▶ Aave V4 / Morpho Blue on Base      the loan, recorded under your wallet
     ▲
     │  exact calls: decoded, simulated on a fresh block, Stills' limit checked
Stills server ── reads Base at one block, prepares and reviews unsigned loan calls
```

- **Home** reads the wallet at one Base block and says, in dollars, how much it could borrow and how much cushion its loans have. A read that failed is called unread, never shown as zero.
- **Get money** (`/borrow`) takes the collateral and the amount you choose, shows the estimated weekly interest cost at the current variable rate and the estimated liquidation price before signing, prepares the exact calls, simulates them, and enforces Stills' limit on the server before your wallet opens. With a stock already deposited on Aave V4, it can also **buy more of that stock with the loan**, in one transaction ([what's new](#whats-new-december-2026)).
- **Interest Back** tracks the interest accruing on loans opened through Stills — Aave V4 or Morpho Blue still charge variable interest, and Stills pays that interest back weekly up to the per-wallet cap, claimed onchain by the borrower's own wallet through [`StillGifts.sol`](contracts/src/StillGifts.sol), while its pool lasts.
- **Repay** (`/repay`) pays an exact amount or all of it, and can take the collateral back in the same review. On Aave V4 tokenized-stock loans with enough collateral headroom, a batch-capable wallet (Base Account, Coinbase Smart Wallet, MetaMask, or OKX Wallet) can also **repay from the stock itself**, with no USDC in the wallet, in one transaction ([what's new](#whats-new-december-2026)).
- **Spend & Loops** (`/spend`) shows what a loan could pay for at Bitrefill (eSIMs, phone top-ups, gift cards, and Kids & toys), priced in USDC, and pays one invoice of up to 210 USDC: with a loan in the same transaction (or in steps, for a wallet that cannot batch calls), or from USDC already in the wallet. **Loops** pair a loan against a company's tokenized stock with a Bitrefill card from that same company in one flow (`AAPLc` / Apple, `AMZNc` / Amazon, `GOOGLc` / Google Play, `METAc` / Meta Quest, `MSFTc` / Xbox — not affiliated with those companies).
- **Agent** (`/agent`) answers questions about your own wallet. A what-if ("what if NVDA falls 30%?") is the engine's arithmetic, not a model's guess. It never signs or sends. A wallet can also mint one soulbound Stills Agent NFT on Base ([`StillAgents.sol`](contracts/src/StillAgents.sol)) and connect its own Telegram bot, which answers the same questions with the same engine, links straight to Stills' review screen (including loan repayments and collateral returns), plays interactive **Call the Reopen** rounds, sends a Season 1 summary on Mondays and Thursdays, and carries Stills' notices about that wallet.
- **Stills Gifts & Season 1** (`/gifts`) distributes project-funded pieces of tokenized stocks for real actions on Stills and runs Season 1 with daily onchain check-ins through [`StillCheckIn.sol`](contracts/src/StillCheckIn.sol), with gifts and prizes claimed onchain by the recipient's own wallet through [`StillGifts.sol`](contracts/src/StillGifts.sol) using server-signed EIP-712 vouchers.
- **Alerts:** a connected Telegram chat is told when a loan's margin falls below 37.5%, below 20%, and when it can be liquidated. With an Agent Pass, the wallet's own bot also sends price alerts for supported Coinbase stocks (`/alerts`).

Your own wallet signs every step: Base Account, Coinbase Wallet, OKX Wallet, MetaMask, Rabby, or any wallet through WalletConnect. A wallet that cannot send a batch gets a loan, standard repayment, or Spend payment in steps, one transaction each, and the server reads each landed step from Base before it asks for the next (repaying directly from collateral requires an atomic batch). Stills adds no fee to a loan or a repayment, and every Stills transaction carries its ERC-8021 Builder Code (`bc_z2uuo4dt`).

A shared link previews as its own card: `/w/<wallet>` as that wallet's check, and a confirmed purchase as the product, its price, the collateral and the protocol, never the wallet.

## What's new (December 2026)

- **Repay from your stock** (2026-12-12). A loan against a tokenized stock on Aave V4 can be repaid with no USDC in the wallet. In one transaction the wallet withdraws just enough of the deposited stock, sells it on KyberSwap with the minimum USDC written into the router's own call, repays, and clears every approval it gave; with Repay all it can take the rest of the stock back as well. Any USDC left over stays in the wallet. It takes a wallet that sends one batch: Coinbase's Base Account (Coinbase Smart Wallet), MetaMask with its smart account, or OKX Wallet. The first live repayment confirmed on Base on 2026-12-12.
- **Buy more with a loan** (2026-12-12). With a stock already deposited on Aave V4, Get money can borrow USDC, buy more of the same stock on KyberSwap and deposit the minimum the router guarantees, in one transaction; anything bought above that minimum stays in the wallet. The limit is Stills' normal limit, measured *before* the purchase, so the position grows to about 1.4× at most: one round, never a loop. It is open only while the U.S. stock market is, and the review shows the yearly cost and what a 30% fall would do to the stake.
- **Every batch wallet, read to the end.** OKX Wallet's EIP-7702 batches are decoded and confirmed onchain like Base Account's and MetaMask's, including the transaction in which the wallet moves the account's delegation. A wallet that sends one transaction at a time hears before any review what it can and cannot do.
- **Assistants know it too.** The private MCP (1.19.0) prepares a repayment from stock (`fromCollateral`), Claude draws that review as Stills' card, and the Agent understands "repay my loan", "give my collateral back" and "close my loan", in English and Russian.

## How Stills sets a limit

1. It reads each asset's collateral factor from the protocol itself, at one Base block.
2. It lends at **50%** of that factor. At Stills' full limit, a new loan's collateral can lose about half its value before liquidation can start; interest narrows that over time.
3. For a stock it lends at **40%** while Wall Street is closed (weekends and market holidays, by a reviewed calendar) and from the day before a company's earnings report to the evening after it, when a price can gap. A new loan counts at 40% from ten minutes before either window begins, since it lands inside it. An earnings calendar that cannot be read, or that leaves a stock out, counts that stock at 40%.
4. A stock whose reference price has gone more than 25 hours of open market without an update also counts at 40%, until a new price arrives. So does a stock whose price time cannot be read: Stills cannot know that price is fresh.
5. It leaves 0.0005 ETH in the wallet for network fees and never counts it.
6. The server refuses a loan above that limit, whatever the screen sent.

The terms are versioned and live in [`lib/still-engine/src/policy.ts`](lib/still-engine/src/policy.ts). Stills' limit is not a recommendation to borrow.

## Who Stills is for

Coinbase's tokenized stocks are available only to persons in eligible jurisdictions outside the United States, and Stills follows that. Before the server hands out the calls of a new loan, a Spend purchase or a stock buy, or makes a new Stills Agent, it reads which country the connection comes from by its IP address ([IP geolocation by DB-IP](https://db-ip.com)) and refuses the United States and its territories, and Cuba, Iran, North Korea and Syria, which are under comprehensive US sanctions. An address it cannot place is refused too.

One exception, and what it rests on: when DB-IP places an address in the United States or a territory but a regional internet registry other than ARIN holds its block, Stills asks that registry's own record of the network (RDAP). A network the registry records in a country Stills is offered in is not refused for its address, and the person confirms as from anywhere else. That record is where the network's holder says it is, which is not proof of where a connection comes from: it is there because DB-IP's data lags blocks that moved from ARIN to another registry (a Frankfurt VPN exit read as American on 2026-11-15). No record, no answer, or a record in a refused place refuses as before, and a sanctioned country is never reopened this way.

Everyone confirms once per sign-in: "I am not a U.S. person, and I am not currently located in the United States, Cuba, Iran, North Korea, Syria, Crimea, or the so-called Donetsk or Luhansk People's Republics." A US citizen abroad is a US person, and no IP address says so. An IP address cannot tell those three regions apart from the rest of Ukraine, so for them the sentence is the check. A link an assistant prepares is checked when the person opens it in their own browser.

What closes a position is never blocked: from anywhere, a wallet can repay its loan, take its collateral back and sell.

## See it for yourself

Nothing here needs an account or a key:

- Base Stocks Maxxing overview, onchain contracts and Builder Code (`bc_z2uuo4dt`): [miorail.xyz/stocksmaxxing](https://miorail.xyz/stocksmaxxing)
- Public product metrics, with exact definitions: [miorail.xyz/metrics](https://miorail.xyz/metrics)
- Stills' terms in force now, with the windows open now and each stock's next earnings date: [miorail.xyz/api/public/still/terms](https://miorail.xyz/api/public/still/terms)
- The public check of any Base wallet: `https://miorail.xyz/w/<address or name>`
- How Stills keeps a loan away from liquidation, for people: [miorail.xyz/safety](https://miorail.xyz/safety)
- The same reads from an assistant: add `https://miorail.xyz/mcp/still` as a connector in Claude, ChatGPT, Grok or Cursor
- Machine-readable x402 paid intelligence catalog (including `still_loan_quote` at `0.002 USDC`): [miorail.xyz/api/x402/intelligence/v1/catalog](https://miorail.xyz/api/x402/intelligence/v1/catalog)

Every answer names the Base block it was read at, so anyone can read the same contracts at that block and compare.

## Why borrow through Stills, and not from Aave or Morpho directly

Stills is not a lender. It never holds collateral or USDC, and it adds no fee to a loan or a repayment. A Stills loan *is* an Aave V4 or Morpho loan: the wallet supplies its collateral and borrows directly from the protocol, and the position is recorded there, under that wallet, where the protocol's own app can manage it as well.

So the real question is what the layer on top adds, because it has to earn the risk it brings. Today it adds four things.

1. **A limit that knows it is lending against stocks.** A protocol's collateral factor is the same at every hour of the week; a stock's risk is not. While Wall Street is closed, on weekends and market holidays, the token keeps trading on Base but its reference price stands still, and the next session can open with a gap. Around a company's earnings report the price can jump either way. Stills lends at 50% of the protocol's own factor, and at 40% for a stock while the market is closed, around that company's report, while its price feed has stopped refreshing, or while its price time cannot be read. Borrowing the protocol's full maximum, the smallest fall in price can start liquidation. Borrowing Stills' full limit, the collateral can fall 50% before it can, or 60% in those windows. That margin is protection the protocol itself does not give.
2. **One answer to "how much can I borrow?"** Every stock and crypto asset in the wallet is counted together, in dollars and plain words, read at one Base block. A read that failed is said to be unread, never shown as zero.
3. **A check before anything is signed.** Every loan shows its estimated weekly interest cost and liquidation price up front, is simulated on a fresh block before the wallet opens, every call is decoded, and the amounts are exact. The server enforces Stills' share, and on Morpho the wallet calls Morpho Blue itself, so nothing is authorized to act for it.
4. **Company after the loan.** The Agent answers what-ifs with the engine's arithmetic. Stills also tracks Interest Back (reimbursed weekly while its pool lasts), shows which dividends reach the token, keeps track of the stock market's hours, and notifies a connected Telegram chat, once per step, when a loan's margin falls below 37.5%, below 20%, and when it can be liquidated.

Get money shows the first point as numbers before the amount is chosen: the protocol's own limit beside Stills', how far the collateral could fall at each, and, when a stock counts lower, why and until when.

Someone at home in Aave or Morpho gains little from this. Stills is for people who hold tokenized stocks, are not DeFi specialists, and want to borrow against their shares without selling them.

## What Stills does not protect you from

- **Liquidation.** Stills' limit keeps a new loan far from it, not out of reach. A fall in price, interest over time or more borrowing can bring a loan to liquidation; liquidators act through the protocol, and Stills cannot stop them.
- **The protocols.** A Stills loan is an Aave V4 or Morpho Blue position. Their contracts, oracles and rates apply; a loan that SPCXc covers also pays Aave's risk premium, up to 10% of the rate.
- **Prices that stand still.** Stock reference prices hold while Wall Street is closed, and PAXG is priced by Chainlink XAU/USD, which holds while the gold market is closed. The next open can gap.
- **An issuer's pause.** A stock's issuer, and the issuers of cbBTC and PAXG, can pause their token's transfers onchain. During a pause a loan can still be repaid, but its collateral cannot be taken back until transfers resume. On Aave a liquidation does not wait for that; on Morpho it waits too, and can follow at once when transfers resume. A new loan against a paused collateral is refused, and the review shows whether it is paused now. WETH cannot be paused.
- **Your own approval.** Stills shows you what a transaction does. If you sign it, it happens.
- **A compromised wallet or device.** Nothing here helps if someone else controls the signer.

## Stills for assistants and x402 agents

| Surface | Auth / Payment | What it can do |
| --- | --- | --- |
| `https://miorail.xyz/mcp/still` | none | Stills' terms, the public check of any Base wallet, what-ifs by Stills' own engine, and what a loan could buy at Bitrefill. Read-only. |
| `https://miorail.xyz/mcp` | none | Tokenized-stock evidence, B20 measurements and Stills' terms. Read-only. |
| `https://miorail.xyz/mcp/private` | OAuth 2.1 with your wallet | Every `/mcp` read and Stills' Bitrefill reads, plus tools bound to the wallet that signed in: its own Stills report, Interest Back status, and review links for a loan, a repayment, a purchase, a stock buy or sale, or a swap. Another wallet's check and a what-if stay on `/mcp/still`. |
| `https://miorail.xyz/api/x402/intelligence/v1/still/loan-quote` | x402 (`0.002 USDC` on Base) | Paid, machine-readable loan quote (`x402-still-loan-quote/v1`): computes borrow capacity, Stills' active limit, market/earnings windows, and borrow cost against a Base wallet or supplied collateral at a pinned Base block, without an account or API key. Catalog at `/api/x402/intelligence/v1/catalog`. |

`miorail_get_my_interest_back` reads what Stills pays back of the connected wallet's loan interest (while its pool lasts) and links to Assets, where the person's own wallet claims it. A tool that prepares an action returns a five-minute link to the same review page Get money opens, bound to your wallet. You review the action there and your wallet signs and submits the transaction. A loan, a repayment and a purchase it links are reviewed by the same server checks as Get money and Repay, Stills' limit included. A chat that draws MCP Apps, as Claude does, shows that review as Stills' card. Tool names, inputs and what each answer guarantees: [docs/MCP.md](docs/MCP.md).

## Miorail underneath

Stills is built on Miorail, which measures tokenized assets on Base before anyone acts on them.

- **Stocks** (`/stocks`): Coinbase's tokenized stocks on Base (B20 tokens; other issuers were removed on 2026-11-18), each named by its exact contract. Miorail measures each exact address at one exact size: what a sale into USDC would return now, and its dividends.
- **Swap AI** (`/routes`): describe a swap in words; Miorail compares the routes it supports, decodes the chosen route's calls against what you approve (routes whose calls Miorail writes itself, or cannot read in full, are simulated too), and your wallet signs it. Afterwards it reconciles what you expected with what landed.

One rule runs through all of it: **no data, no score.** A measurement that did not happen is never shown as zero, safe, or a recommendation.

On a stock's card the two questions are kept apart: *is there an answer right now* (a router quote is open for about twenty seconds, and past that the card says `Price expired`) and *what that answer costs*, graded against the reviewed slippage policy, so a round trip that returns $0.94 on $1,000 is never drawn in the colour of a good market. Every absence says whose it is: `No cash route found` is the market, `This route source does not cover this token` is Miorail's coverage, `Venue declined to quote` is the venue's own rule, and `Our read failed` is ours. On 2026-09-04, measured at a $1,000 sale into USDC, 10 of the then 13 Coinbase representations held a cash route.

In Coinbase Wallet (formerly Base App), Stills opens as an ordinary web page in the in-app browser, and the wallet the app holds signs in place. Coinbase Wallet's mini apps were retired: the app lists Stills through its Base Dashboard registration, which the page's `base:app_id` names. The manifest at `https://miorail.xyz/.well-known/farcaster.json` is for Farcaster, where it opens `https://miorail.xyz/` as a mini app.

## Execution boundary

- Miorail never stores a user's private key, signs for the user, or broadcasts a raw transaction from the server.
- The server builds exact unsigned calls; the person's own wallet signs them and sends them itself.
- The client never supplies route calldata, router, recipient, spender, deadline, or minimum output.
- Blueprint hashes bind intent, candidate, evidence, approved calls, wallet, chain, and expiry.
- Provider output is independently decoded and checked before wallet approval.
- Receipt success alone is insufficient. A Route Proof reconciles expected and actual asset and position changes, and gas.
- RPC URLs, secrets, approval URLs, paid response bodies and delivery secrets do not enter public evidence or rendered traces.
- Before a tokenized-stock clearance is minted, the token's own onchain transfer policy is asked about that exact wallet, and a measured denial refuses. It is the issuer's own per-address rule; where Stills is offered is a separate check, above.
- An assistant can prepare a review. The person's wallet authorises and submits the transaction. For a tokenized-stock action, the server issues clearance in the person's own session after rechecking the terms. The clearance expires in minutes.
- The public Builder Code (`bc_z2uuo4dt`) travels as an optional `dataSuffix` capability on `wallet_sendCalls`. A wallet that does not name that capability gets the same ERC-8021 suffix appended to each call's data, which the contracts ignore; a call that already carries the code is never suffixed twice. Attribution never changes what a call does and never blocks a transaction.

More in [docs/SECURITY-MODEL.md](docs/SECURITY-MODEL.md).

## Stills contracts on Base

Stills deploys **no lending, vault, or proxy contracts**. Every loan, repayment, collateral withdrawal, and swap goes directly from your wallet to **Aave V4**, **Morpho Blue**, or the quoted router on Base — Stills never takes custody of user collateral or USDC.

Stills maintains only **three small, standalone contracts** on Base Mainnet (`8453`), compiled with `solc 0.8.24` (`via_ir = true`, `optimizer_runs = 200`). Sourcify verified **creation and runtime bytecode as exact matches** for all three against the exact source files in this repository:

| Contract | Purpose | Base Mainnet (`8453`) address | Verification | Tests |
| --- | --- | --- | --- | --- |
| [StillAgents.sol](contracts/src/StillAgents.sol) | Soulbound ERC-721 / ERC-5192 Stills Agent NFT, one per wallet. | [`0x7D21311f43BdaaF1Adbe119f1b82d627dDe2F1C8`](https://basescan.org/address/0x7D21311f43BdaaF1Adbe119f1b82d627dDe2F1C8) | [Sourcify (exact match)](https://repo.sourcify.dev/8453/0x7D21311f43BdaaF1Adbe119f1b82d627dDe2F1C8) · [API](https://sourcify.dev/server/v2/contract/8453/0x7D21311f43BdaaF1Adbe119f1b82d627dDe2F1C8?fields=compilation) | [StillAgents.t.sol](contracts/test/StillAgents.t.sol) |
| [StillGifts.sol](contracts/src/StillGifts.sol) | Holds project-funded tokenized stocks and USDC, paying wallet claims verified by EIP-712 vouchers (gifts, Interest Back, Season 1 prizes). | [`0xeC8EAa6E46b640B0E1aFD899BFfc8cf8ef5d94F4`](https://basescan.org/address/0xeC8EAa6E46b640B0E1aFD899BFfc8cf8ef5d94F4) | [Sourcify (exact match)](https://repo.sourcify.dev/8453/0xeC8EAa6E46b640B0E1aFD899BFfc8cf8ef5d94F4) · [API](https://sourcify.dev/server/v2/contract/8453/0xeC8EAa6E46b640B0E1aFD899BFfc8cf8ef5d94F4?fields=compilation) | [StillGifts.t.sol](contracts/test/StillGifts.t.sol) |
| [StillCheckIn.sol](contracts/src/StillCheckIn.sol) | Ownerless daily UTC onchain check-in and consecutive-day streak counter for Season 1. | [`0xDaBd68e37c793AfdA124407cB89D87B619875494`](https://basescan.org/address/0xDaBd68e37c793AfdA124407cB89D87B619875494) | [Sourcify (exact match)](https://repo.sourcify.dev/8453/0xDaBd68e37c793AfdA124407cB89D87B619875494) · [API](https://sourcify.dev/server/v2/contract/8453/0xDaBd68e37c793AfdA124407cB89D87B619875494?fields=compilation) | [StillCheckIn.t.sol](contracts/test/StillCheckIn.t.sol) |

### What these contracts can and cannot do

- **`StillAgents.sol` (`0x7D21…F1C8`):** Mints at most one non-transferable Stills Agent per wallet (`tokenId = uint256(uint160(wallet))`). Transfers and approvals always revert (`Soulbound()`). Mint payments (ETH or USDC / EIP-2612 permit) forward atomically to `payee` in the same call, so the contract holds zero balance. Only the holder can call `burn()`. The owner (an operator key held off the API server) can only update prices, `payee`, `mintOpen`, `baseUri`, and two-step ownership — it can never seize, freeze, move, or burn any holder's token.
- **`StillGifts.sol` (`0xeC8E…94F4`):** Holds only project-funded gift, Interest Back, and prize inventory — never user deposits or collateral. Each recipient submits their own `claim(...)` transaction with a server-signed EIP-712 voucher (`Gift(wallet, kind, token, amount, deadline)`). Onchain checks enforce a single claim per `(wallet, kind)` bitmask, a per-token `maxAmount` cap, voucher `deadline`, EIP-2 low-`s` signature validation, and reentrancy protection. The owner (operator key held off the API server) can rotate `signer`, update `maxAmount`, pause claims, withdraw unspent project inventory, and transfer ownership in two steps; once claimed, tokens belong exclusively to the recipient.
- **`StillCheckIn.sol` (`0xDaBd…5494`):** Records at most one check-in per wallet per UTC day (`block.timestamp / 1 days`) and emits `CheckedIn(wallet, day, streak)`. Takes no ETH or tokens, holds no funds, and has no owner, admin, pause switch, or upgrade path. Trailing calldata after the function selector (such as an ERC-8021 Builder Code) is ignored.

### Verify locally with Foundry

```bash
cd contracts
forge test --no-match-contract Fork
```

To also run the Base mainnet USDC permit fork test against live Base state:

```bash
cd contracts
BASE_FORK_RPC=<your-base-rpc-url> forge test --match-path test/StillAgentsFork.t.sol
```

## Proven on Base mainnet

Swaps have completed owner-verified journeys in both directions, each reconciled into a Route Proof:

```text
USDC → ETH → Route Proof reconciled
ETH  → USDC → Route Proof reconciled
```

A tokenized-stock buy settled through the surface it was designed for: an assistant prepared it and could not sign it.

```text
ChatGPT → private MCP → prepare → the owner's own wallet signed it
tx    0xfa730a78719cad081ffe2b0690498858eef4efa5a61a74f05ff0166ff3e7f6fb
block 50,884,282
in    100,000 atoms USDC  ($0.100000)
out    43,417 atoms NVDAc (expected 43,435, minimum 43,217)
```

One buy, of the primary representation, at ten cents. What it establishes is the chain of custody over the request: the assistant never held a key, never wrote calldata, and never broadcast. Public product metrics, with exact definitions: [miorail.xyz/metrics](https://miorail.xyz/metrics).

## Repository map

The product name is Miorail; the `@mioagent/*` package namespace remains for compatibility.

| Path | Responsibility |
| --- | --- |
| `artifacts/api-server` | Express API, authenticated product routes, the three MCP servers, workers, and reconciliation. |
| `artifacts/interface` | The Stills web app at miorail.xyz, which Coinbase Wallet (formerly Base App) opens in its in-app browser, and Stills' Farcaster mini app. |
| `artifacts/miniapp` | Earlier Next.js surface (retired on production; `/app` now redirects to `/`). |
| `contracts/src`, `contracts/test` | Base Mainnet contracts (`StillAgents.sol`, `StillGifts.sol`, `StillCheckIn.sol`) and their Foundry test suites (`contracts/legacy` holds an undeployed historical Sepolia experiment). |
| `lib/still-engine` | Stills' terms, the Mirror engine and its Morpho and Aave arithmetic. |
| `lib/route-domain`, `lib/route-storage` | Versioned contracts, stable hashes, additive persistence, and append-only proof history. |
| `lib/intent-engine`, `lib/route-engine`, `lib/route-card` | Typed intent, deterministic comparison, and Route Card projection. |
| `lib/swap-adapters`, `lib/earn-engine` | Provider-neutral swap adapters and Earn comparison. |
| `lib/security`, `lib/transaction-composer` | Safety Kernel and exact unsigned Blueprint construction. |
| `lib/route-proof`, `lib/proof-verifier` | Expected-versus-actual reconciliation and independent integrity verification. |
| `lib/opportunity-rail`, `lib/b20-control` | B20 measurement, controls, project claims, and Fundamental Intelligence. |
| `lib/rwa-market-reality`, `lib/rwa-issuer`, `lib/rwa-dossier` | Tokenized-stock identity, per-issuer adapters, market-reality comparison, use-and-access evidence, and the address dossier. |
| `lib/commerce-engine` | Bitrefill's catalogue and invoices, for Spend. |
| `lib/mcp`, `lib/tools` | Wallet MCP transport, classification, and constrained execution. |
| `lib/x402-gateway`, `lib/paid-intelligence`, `lib/intelligence-budget` | Paid evidence, reservations, charging, and reconciliation. |
| `lib/wallet-actions` | Wallet approval and submission, and ERC-8021 attribution. |
| `lib/ui`, `lib/api-zod`, `lib/api-client-react` | Shared screens and runtime-validated contracts. |

Which swap, earn and extension integrations are live, and how far each is proven: [docs/PLUGIN_REGISTRY.md](docs/PLUGIN_REGISTRY.md). It predates Stills: Stills' lending and Spend are described above.

## Contributing and security

- Contributing: [CONTRIBUTING.md](CONTRIBUTING.md)
- Security policy: [SECURITY.md](SECURITY.md). **Do not file security bugs as public issues.**
- What Miorail guarantees, and what it does not: [docs/SECURITY-MODEL.md](docs/SECURITY-MODEL.md)

## Safety notice

Miorail is experimental software. Evidence, measurements, project verification, and Route Proofs are not investment recommendations or guarantees of safety, liquidity, execution, or future value.

Do not use Miorail with funds you cannot afford to lose.

## Licence

All rights are reserved for the project-owned material in this repository
that has no separate or earlier licence. Using, copying, modifying,
distributing or commercially exploiting it, or building on it, requires
prior written permission, except as permitted by law. GitHub's Terms of
Service let any GitHub user view and fork a public repository on GitHub;
they grant nothing beyond that. See [LICENSE](LICENSE) and [NOTICE](NOTICE).

Earlier grants stay with the versions they were made for: the source in the
[public snapshot of 2026-12-09](https://github.com/mioku50/miorail/tree/96b3d0bc9293dc81e5d41cb43dba37ef80e7636f)
under [AGPL-3.0-only](LICENSE-AGPL-3.0), and the files published under the
Business Source License 1.1 from 2026-12-09 to 2026-12-12. Deployed contract
source and third-party material keep their own licences. The project name and
logos are not licensed.

## Authorship

Miorail is maintainer-directed and developed with extensive AI-assisted
engineering. The commit history says so as it happened: most commits carry the
identity of the AI coding assistant that wrote them, beside the maintainer's
own, `Miorail Development` for an earlier agent's work, and CI's. One person
directs the work and is accountable for it; the assistants are instruments, not
contributors.

Every claim this repository makes about what Miorail measured is expected to be
reproducible from the code and the evidence it stores, whoever or whatever
typed it.
