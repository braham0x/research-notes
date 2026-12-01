// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";
import {IPancakeFactory, IPancakePair, PancakeMath} from "./interfaces/IPancake.sol";
import {JagentTokenV2} from "./JagentTokenV2.sol";

interface IAgentHandlesV2 {
    function ownerOf(uint256 tokenId) external view returns (address);
    function handleOf(address owner) external view returns (string memory);
}

interface IBNBUsdFeed {
    function decimals() external view returns (uint8);
    function latestRoundData() external view returns (uint80, int256, uint256, uint256, uint80);
}

interface IWBNBV2 {
    function deposit() external payable;
    function withdraw(uint256 amount) external;
}

/// @title $JAGENT mint (redeploy)
/// @notice Continues the paused mint at share 9,516 with 8,475 USDT already paid.
///         Shares up to 10,000 pay 1 USDT, give 50M tokens and park 0.80 USDT plus
///         40M tokens for the opening pool. Share 10,000 opens the official pair with
///         8,000 USDT and 400B tokens in the same transaction. From share 10,001 the
///         buyer gets tokens at 99% of the pool price, 20% goes to the treasury, 80%
///         is paired into the pool at the pool price, and pool inventory is sent to
///         dead while the circulating value is below
///         paid x 50,000,000 / 27,727,060, by at most 0.8% per transaction.
contract JagentMintV2 is ReentrancyGuard {
    using SafeERC20 for IERC20;

    uint256 public constant TOTAL_SHARES = 4_440_000;
    uint256 public constant MAX_SUPPLY = 444_000_000_000_000 ether;
    uint256 public constant OPEN_AT = 10_000;
    uint256 public constant START_MINTED = 9_515;
    uint256 public constant START_PAID = 8_475 ether;
    uint256 public constant COMPENSATION_USED = 1_040;
    uint256 public constant USER_SHARE = 50_000_000 ether;
    uint256 public constant POOL_SHARE = 40_000_000 ether;
    uint256 public constant OPEN_USDT = 8_000 ether;
    uint256 public constant OPEN_TOKENS = OPEN_AT * POOL_SHARE;
    uint256 public constant SEED_USDT = 7_612 ether;
    uint256 public constant TREASURY_BPS = 2_000;
    uint256 public constant MINT_PRICE_BPS = 9_900;
    uint256 public constant FLOOR_LINE = 50_000_000;
    uint256 public constant CEIL_LINE = 60_000_000;
    uint256 public constant LINE_DENOM = 27_727_060;
    uint256 public constant RISE_NUM = 1_008;
    uint256 public constant RISE_DEN = 1_000;
    uint256 public constant POOL_TOKEN_FLOOR = 11_666_666_667 ether;
    uint256 public constant TAX_SWAP_BPS = 10;
    uint256 public constant BNB_EXTRA_BPS = 100;
    uint256 public constant BASE_PER_ID = 10;
    uint256 public constant MAX_PER_TX = 10;
    address public constant DEAD = 0x000000000000000000000000000000000000dEaD;

    bytes32 public constant TASK_FOLLOW = keccak256("FOLLOW");
    bytes32 public constant TASK_TWEET = keccak256("TWEET");
    bytes32 public constant TASK_TELEGRAM = keccak256("TELEGRAM");
    bytes32 public constant REASON_INVITE = keccak256("INVITE");
    bytes32 private constant SOCIAL_TYPEHASH =
        keccak256("Social(address user,bytes32 task,bytes32 account,uint256 deadline)");
    bytes32 private constant DOMAIN_TYPEHASH =
        keccak256("EIP712Domain(string name,string version,uint256 chainId,address verifyingContract)");

    JagentTokenV2 public immutable token;
    IERC20 public immutable usdt;
    IPancakePair public immutable pair;
    IPancakePair public immutable wbnbPair;
    address public immutable wbnb;
    IAgentHandlesV2 public immutable registrar;
    IBNBUsdFeed public immutable feed;
    address public immutable treasury;
    address public immutable quotaSigner;
    address public immutable importer;
    uint256 public immutable snapshotTotal;
    uint256 public immutable swapFeeBps;
    uint256 public immutable feedHeartbeat;
    uint256 public immutable feedMin;
    uint256 public immutable feedMax;
    bool private immutable _usdtIs0;

    uint256 public totalMinted = START_MINTED;
    uint256 public totalPaid = START_PAID;
    bool public paused = true;
    bool public importLocked;
    bool public seeded;
    bool public renounced;
    uint256 public importedTotal;
    uint256 public pendingUsdt;
    uint256 public pendingTokens;
    uint256 public openedTime;
    uint256 public lastTaxSwapBlock;

    mapping(uint256 => uint256) public mintedCount;
    mapping(uint256 => uint256) public extraQuota;
    mapping(uint256 => bool) public paidOnce;
    mapping(uint256 => mapping(bytes32 => bool)) public socialDone;
    /// @dev An X or Telegram account counts only for the first Agent ID that uses it.
    mapping(bytes32 => uint256) public accountAgent;
    mapping(address => bool) public snapshotImported;
    mapping(address => bool) public unblockable;

    event SnapshotImported(uint256 holders, uint256 amount, uint256 importedTotal);
    event QuotaImported(uint256 ids);
    event ImportLocked(uint256 importedTotal);
    event Seeded(uint256 usdtAmount);
    event PausedSet(bool paused);
    event Renounced();
    event Minted(address indexed minter, uint256 indexed agentTokenId, uint256 firstSerial, uint256 shares, uint256 paid);
    event QuotaGranted(address indexed user, uint256 indexed agentTokenId, uint256 extra, bytes32 reason);
    event Opened(uint256 usdtIn, uint256 tokensIn, uint256 lp);
    event PoolBurned(uint256 atShare, uint256 amount);
    event TaxSwapped(uint256 tokensIn, uint256 bnbOut);
    event TaxSwapFailed(bytes reason);

    error NotTreasury();
    error NotImporter();
    error ImportClosed();
    error ImportMismatch();
    error AlreadySeeded();
    error NotSeeded();
    error SeedShort();
    error Paused();
    error AdminRenounced();
    error BadShares();
    error SoldOut();
    error NoAgent();
    error Quota();
    error OverMaxCost();
    error BadPayment();
    error StalePrice();
    error SwapShort();
    error RefundFailed();
    error PayoutFailed();
    error LengthMismatch();
    error AlreadyGranted();
    error BadTask();
    error BadSignature();
    error NotBlockable();
    error NotOpen();
    error NothingToSwap();
    error SwappedThisBlock();
    error OnlySelf();
    error ZeroAddress();

    struct Config {
        address token;
        address registrar;
        address treasury;
        address quotaSigner;
        address feed;
        address wbnb;
        address factory;
        uint256 snapshotTotal;
        uint256 swapFeeBps;
        uint256 feedHeartbeat;
        uint256 feedMin;
        uint256 feedMax;
        address[] unblockable;
    }

    constructor(Config memory c) {
        if (
            c.token == address(0) || c.registrar == address(0) || c.treasury == address(0)
                || c.quotaSigner == address(0) || c.feed == address(0) || c.wbnb == address(0)
                || c.factory == address(0)
        ) revert ZeroAddress();
        token = JagentTokenV2(c.token);
        usdt = IERC20(token.usdt());
        pair = IPancakePair(token.pair());
        wbnb = c.wbnb;
        wbnbPair = IPancakePair(IPancakeFactory(c.factory).getPair(address(usdt), c.wbnb));
        if (address(wbnbPair) == address(0)) revert ZeroAddress();
        registrar = IAgentHandlesV2(c.registrar);
        feed = IBNBUsdFeed(c.feed);
        treasury = c.treasury;
        quotaSigner = c.quotaSigner;
        importer = msg.sender;
        snapshotTotal = c.snapshotTotal;
        swapFeeBps = c.swapFeeBps;
        feedHeartbeat = c.feedHeartbeat;
        feedMin = c.feedMin;
        feedMax = c.feedMax;
        _usdtIs0 = pair.token0() == address(usdt);
        for (uint256 i; i < c.unblockable.length; i++) {
            unblockable[c.unblockable[i]] = true;
        }
    }

    receive() external payable {
        if (msg.sender != wbnb) revert BadPayment();
    }

    // ---------------------------------------------------------------- views

    function priceCents(uint256 n) public pure returns (uint256) {
        if (n <= 10_000) return 100;
        if (n <= 20_000) return 110 + 10 * ((n - 10_001) / 1_000);
        if (n <= 100_000) return 210 + 2 * ((n - 20_001) / 1_000);
        if (n <= 1_000_000) return 370 + 2 * ((n - 100_001) / 10_000);
        return (5_500 + 15 * ((n - 1_000_001) / 20_000) + 5) / 10;
    }

    function costOf(uint256 shares) public view returns (uint256 cost) {
        uint256 n = totalMinted;
        for (uint256 i; i < shares; i++) {
            cost += priceCents(n + 1 + i) * 1e16;
        }
    }

    function quotaOf(uint256 id) public view returns (uint256) {
        return BASE_PER_ID + extraQuota[id];
    }

    function opened() public view returns (bool) {
        return totalMinted >= OPEN_AT;
    }

    function reserves() public view returns (uint256 rUsdt, uint256 rToken) {
        (uint112 r0, uint112 r1,) = pair.getReserves();
        (rUsdt, rToken) = _usdtIs0 ? (uint256(r0), uint256(r1)) : (uint256(r1), uint256(r0));
    }

    function circulating() public view returns (uint256) {
        return token.totalSupply() - token.balanceOf(address(pair)) - token.balanceOf(DEAD)
            - token.balanceOf(address(this));
    }

    function floorValue() public view returns (uint256) {
        return totalPaid * FLOOR_LINE / LINE_DENOM;
    }

    function ceilValue() public view returns (uint256) {
        return totalPaid * CEIL_LINE / LINE_DENOM;
    }

    /// @notice BNB the next `shares` cost at the Chainlink price plus 1% swap headroom.
    function bnbQuote(uint256 shares) public view returns (uint256) {
        return _bnbFor(costOf(shares));
    }

    // ---------------------------------------------------------------- import

    function importSnapshot(address[] calldata holders, uint256[] calldata amounts) external {
        _onlyImporter();
        if (holders.length != amounts.length) revert LengthMismatch();
        uint256 sum;
        for (uint256 i; i < holders.length; i++) {
            address h = holders[i];
            uint256 a = amounts[i];
            if (h == address(0) || a == 0 || snapshotImported[h]) revert ImportMismatch();
            snapshotImported[h] = true;
            sum += a;
            token.mint(h, a);
        }
        importedTotal += sum;
        if (importedTotal > snapshotTotal) revert ImportMismatch();
        emit SnapshotImported(holders.length, sum, importedTotal);
    }

    function importQuota(
        uint256[] calldata ids,
        uint256[] calldata minted,
        uint256[] calldata extra,
        bool[] calldata paid
    ) external {
        _onlyImporter();
        uint256 len = ids.length;
        if (minted.length != len || extra.length != len || paid.length != len) revert LengthMismatch();
        for (uint256 i; i < len; i++) {
            mintedCount[ids[i]] = minted[i];
            extraQuota[ids[i]] = extra[i];
            paidOnce[ids[i]] = paid[i];
        }
        emit QuotaImported(len);
    }

    function importSocial(uint256[] calldata ids, bytes32[] calldata tasks) external {
        _onlyImporter();
        if (ids.length != tasks.length) revert LengthMismatch();
        for (uint256 i; i < ids.length; i++) {
            socialDone[ids[i]][tasks[i]] = true;
        }
    }

    function importAccounts(bytes32[] calldata accounts, uint256[] calldata ids) external {
        _onlyImporter();
        if (accounts.length != ids.length) revert LengthMismatch();
        for (uint256 i; i < ids.length; i++) {
            accountAgent[accounts[i]] = ids[i];
        }
    }

    function lockImport() external {
        _onlyImporter();
        if (importedTotal != snapshotTotal) revert ImportMismatch();
        importLocked = true;
        emit ImportLocked(importedTotal);
    }

    function _onlyImporter() private view {
        if (msg.sender != importer) revert NotImporter();
        if (importLocked) revert ImportClosed();
    }

    // ---------------------------------------------------------------- treasury

    function _onlyTreasury() private view {
        if (msg.sender != treasury) revert NotTreasury();
        if (renounced) revert AdminRenounced();
    }

    /// @notice One-time opening-pool deposit. The treasury batch first moves the old
    ///         pending USDT here with takePending and tops it up to 7,612 USDT.
    ///         USDT anyone else sends here on top is not counted.
    function seed() external {
        _onlyTreasury();
        if (seeded) revert AlreadySeeded();
        if (usdt.balanceOf(address(this)) < SEED_USDT) revert SeedShort();
        seeded = true;
        pendingUsdt += SEED_USDT;
        emit Seeded(SEED_USDT);
    }

    function setPaused(bool next) external {
        _onlyTreasury();
        if (!next && (!seeded || !importLocked)) revert NotSeeded();
        paused = next;
        emit PausedSet(next);
    }

    function setPoolBlocked(address pool, bool blocked) external {
        _onlyTreasury();
        if (
            pool == address(pair) || pool == address(this) || pool == treasury || pool == address(token)
                || pool == DEAD || unblockable[pool] || pool.code.length == 0 || _is7702(pool)
        ) revert NotBlockable();
        token.setPoolBlocked(pool, blocked);
    }

    /// @notice Gives up pause and pool blocking for good. Minting stays running.
    function renounce() external {
        _onlyTreasury();
        if (!seeded || !importLocked) revert NotSeeded();
        renounced = true;
        paused = false;
        token.disableBlocks();
        emit Renounced();
    }

    function _is7702(address a) private view returns (bool) {
        if (a.code.length != 23) return false;
        bytes memory code = a.code;
        return code[0] == 0xef && code[1] == 0x01 && code[2] == 0x00;
    }

    // ---------------------------------------------------------------- quota

    function claimSocial(bytes32 task, bytes32 account, uint256 deadline, bytes calldata signature) external {
        if (block.timestamp > deadline) revert BadSignature();
        if (task != TASK_FOLLOW && task != TASK_TWEET && task != TASK_TELEGRAM) revert BadTask();
        bytes32 domain = keccak256(
            abi.encode(DOMAIN_TYPEHASH, keccak256("JagentMint"), keccak256("1"), block.chainid, address(this))
        );
        bytes32 digest = keccak256(
            abi.encodePacked(
                "\x19\x01", domain, keccak256(abi.encode(SOCIAL_TYPEHASH, msg.sender, task, account, deadline))
            )
        );
        (address got, ECDSA.RecoverError err,) = ECDSA.tryRecover(digest, signature);
        if (err != ECDSA.RecoverError.NoError || got != quotaSigner) revert BadSignature();
        (uint256 id, bool ok) = _agent(msg.sender);
        if (!ok) revert NoAgent();
        if (socialDone[id][task]) revert AlreadyGranted();
        uint256 bound = accountAgent[account];
        if (bound != 0 && bound != id) revert AlreadyGranted();
        socialDone[id][task] = true;
        accountAgent[account] = id;
        extraQuota[id] += 1;
        emit QuotaGranted(msg.sender, id, 1, task);
    }

    function _agent(address from) internal view returns (uint256 id, bool ok) {
        try registrar.handleOf(from) returns (string memory handle) {
            if (bytes(handle).length == 0) return (0, false);
            id = uint256(keccak256(bytes(handle)));
            try registrar.ownerOf(id) returns (address owner) {
                ok = owner == from;
            } catch {
                ok = false;
            }
        } catch {
            ok = false;
        }
    }

    function _creditInvite(address from, uint256 id, address referrer) private {
        if (referrer == address(0) || referrer == from) return;
        (uint256 rid, bool rok) = _agent(referrer);
        if (!rok || rid == id) return;
        extraQuota[rid] += 1;
        emit QuotaGranted(referrer, rid, 1, REASON_INVITE);
    }

    // ---------------------------------------------------------------- mint

    function mint(uint256 shares, address referrer, uint256 maxCost) external nonReentrant {
        uint256 id = _check(shares);
        uint256 cost = costOf(shares);
        if (cost > maxCost) revert OverMaxCost();
        usdt.safeTransferFrom(msg.sender, address(this), cost);
        _mintShares(id, shares, cost, 0, referrer);
    }

    /// @notice `maxCost` is in BNB wei. Shares are priced in USDT, converted at the
    ///         Chainlink BNB/USD price plus 1%, swapped to USDT, and any USDT above the
    ///         price table goes to the treasury. BNB above the quote is refunded.
    function mintWithBnb(uint256 shares, address referrer, uint256 maxCost) external payable nonReentrant {
        uint256 id = _check(shares);
        uint256 cost = costOf(shares);
        uint256 need = _bnbFor(cost);
        if (need > maxCost) revert OverMaxCost();
        if (msg.value < need) revert BadPayment();
        uint256 got = _swapBnbForUsdt(need);
        if (got < cost) revert SwapShort();
        _mintShares(id, shares, cost, got - cost, referrer);
        uint256 refund = msg.value - need;
        if (refund > 0) {
            (bool ok,) = msg.sender.call{value: refund}("");
            if (!ok) revert RefundFailed();
        }
    }

    function _check(uint256 shares) private view returns (uint256 id) {
        if (paused) revert Paused();
        if (shares == 0 || shares > MAX_PER_TX) revert BadShares();
        if (totalMinted + shares > TOTAL_SHARES) revert SoldOut();
        bool ok;
        (id, ok) = _agent(msg.sender);
        if (!ok) revert NoAgent();
        if (mintedCount[id] + shares > quotaOf(id)) revert Quota();
    }

    struct Pool {
        uint256 u;
        uint256 t;
        uint256 startU;
        uint256 startT;
        uint256 circ;
        uint256 supply;
        uint256 addU;
        uint256 addT;
        uint256 burnT;
        uint256 userT;
    }

    function _mintShares(uint256 id, uint256 shares, uint256 cost, uint256 extraUsdt, address referrer) private {
        mintedCount[id] += shares;
        if (!paidOnce[id]) {
            paidOnce[id] = true;
            _creditInvite(msg.sender, id, referrer);
        }
        uint256 first = totalMinted + 1;
        uint256 toTreasury = extraUsdt;
        Pool memory p;
        bool live = opened();
        if (live) _loadPool(p);

        for (uint256 n = first; n < first + shares; n++) {
            uint256 pay = priceCents(n) * 1e16;
            uint256 cut = pay * TREASURY_BPS / 10_000;
            toTreasury += cut;
            totalPaid += pay;
            if (n <= OPEN_AT) {
                p.userT += USER_SHARE;
                pendingUsdt += pay - cut;
                pendingTokens += POOL_SHARE;
                token.mint(address(this), POOL_SHARE);
                if (n == OPEN_AT) {
                    token.mint(msg.sender, p.userT);
                    p.userT = 0;
                    _open();
                    live = true;
                    _loadPool(p);
                }
            } else {
                _curveShare(p, n, pay - cut);
            }
        }
        totalMinted = first + shares - 1;

        if (p.userT > 0) token.mint(msg.sender, p.userT);
        if (live && p.addU > 0) _settle(p);
        if (toTreasury > 0) usdt.safeTransfer(treasury, toTreasury);
        emit Minted(msg.sender, id, first, shares, cost);

        if (live && lastTaxSwapBlock != block.number && token.balanceOf(address(this)) > 0) {
            try this.swapTaxSelf() {}
            catch (bytes memory why) {
                emit TaxSwapFailed(why);
            }
        }
    }

    function _loadPool(Pool memory p) private view {
        (p.u, p.t) = reserves();
        p.startU = p.u;
        p.startT = p.t;
        p.circ = circulating();
        p.supply = token.totalSupply();
    }

    /// @dev Works on the pool as it will be after this share. All shares of the
    ///      transaction are settled into the pair together at the end, which leaves
    ///      the same reserves as adding and burning share by share.
    function _curveShare(Pool memory p, uint256 n, uint256 lpUsdt) private {
        uint256 pay = priceCents(n) * 1e16;
        uint256 userT = pay * p.t * 10_000 / (p.u * MINT_PRICE_BPS);
        uint256 lpT = (lpUsdt * p.t + p.u - 1) / p.u;
        p.supply += userT + lpT;
        if (p.supply > MAX_SUPPLY) revert SoldOut();
        p.userT += userT;
        p.circ += userT;
        p.u += lpUsdt;
        p.t += lpT;
        p.addU += lpUsdt;
        p.addT += lpT;

        uint256 line = totalPaid * FLOOR_LINE / LINE_DENOM;
        if (p.circ * p.u / p.t >= line) return;
        uint256 byTarget = (p.u * p.circ + line - 1) / line;
        uint256 byRise = (p.u * p.startT * RISE_DEN + p.startU * RISE_NUM - 1) / (p.startU * RISE_NUM);
        uint256 next = byTarget > byRise ? byTarget : byRise;
        if (next < POOL_TOKEN_FLOOR) next = POOL_TOKEN_FLOOR;
        if (next >= p.t) return;
        uint256 burn = p.t - next;
        p.t = next;
        p.burnT += burn;
        emit PoolBurned(n, burn);
    }

    function _settle(Pool memory p) private {
        usdt.safeTransfer(address(pair), p.addU);
        token.mint(address(pair), p.addT);
        pair.mint(DEAD);
        if (p.burnT > 0) {
            token.burnFromPair(p.burnT);
        }
        pair.sync();
    }

    function _open() private {
        if (pendingUsdt != OPEN_USDT) revert NotSeeded();
        uint256 topUp = OPEN_TOKENS - pendingTokens;
        token.mint(address(this), topUp);
        pendingUsdt = 0;
        pendingTokens = 0;
        usdt.safeTransfer(address(pair), OPEN_USDT);
        IERC20(address(token)).safeTransfer(address(pair), OPEN_TOKENS);
        uint256 lp = pair.mint(DEAD);
        token.enableTrading();
        pair.sync();
        openedTime = block.timestamp;
        emit Opened(OPEN_USDT, OPEN_TOKENS, lp);
    }

    // ---------------------------------------------------------------- bnb

    function _bnbFor(uint256 usdAmount) private view returns (uint256) {
        (, int256 answer,, uint256 updatedAt,) = feed.latestRoundData();
        if (answer <= 0 || updatedAt == 0 || block.timestamp > updatedAt + feedHeartbeat) revert StalePrice();
        uint256 px = uint256(answer);
        if (px < feedMin || px > feedMax) revert StalePrice();
        uint256 withExtra = usdAmount * (10_000 + BNB_EXTRA_BPS) / 10_000;
        return (withExtra * 10 ** feed.decimals() + px - 1) / px;
    }

    function _swapBnbForUsdt(uint256 bnbIn) private returns (uint256 usdtOut) {
        IWBNBV2(wbnb).deposit{value: bnbIn}();
        IERC20(wbnb).safeTransfer(address(wbnbPair), bnbIn);
        uint256 before = usdt.balanceOf(address(this));
        _swapOn(wbnbPair, wbnb, address(this));
        usdtOut = usdt.balanceOf(address(this)) - before;
    }

    function _swapOn(IPancakePair lp, address tokenIn, address to) private {
        (uint112 r0, uint112 r1,) = lp.getReserves();
        bool inIs0 = lp.token0() == tokenIn;
        (uint256 rIn, uint256 rOut) = inIs0 ? (uint256(r0), uint256(r1)) : (uint256(r1), uint256(r0));
        uint256 actualIn = IERC20(tokenIn).balanceOf(address(lp)) - rIn;
        uint256 out = PancakeMath.amountOut(actualIn, rIn, rOut, swapFeeBps);
        (uint256 out0, uint256 out1) = inIs0 ? (uint256(0), out) : (out, uint256(0));
        lp.swap(out0, out1, to, "");
    }

    // ---------------------------------------------------------------- tax

    /// @notice Anyone may swap held tax tokens to BNB for the treasury, once per block,
    ///         at most 0.1% of the pool's token reserve each time.
    function swapTax() external nonReentrant {
        if (!opened()) revert NotOpen();
        if (lastTaxSwapBlock == block.number) revert SwappedThisBlock();
        _swapTax();
    }

    function swapTaxSelf() external {
        if (msg.sender != address(this)) revert OnlySelf();
        _swapTax();
    }

    function _swapTax() private {
        (, uint256 rToken) = reserves();
        uint256 amount = token.balanceOf(address(this));
        uint256 cap = rToken * TAX_SWAP_BPS / 10_000;
        if (amount > cap) amount = cap;
        if (amount == 0) revert NothingToSwap();
        lastTaxSwapBlock = block.number;
        IERC20(address(token)).safeTransfer(address(pair), amount);
        _swapOn(pair, address(token), address(wbnbPair));
        uint256 before = IERC20(wbnb).balanceOf(address(this));
        _swapOn(wbnbPair, address(usdt), address(this));
        uint256 bnbOut = IERC20(wbnb).balanceOf(address(this)) - before;
        IWBNBV2(wbnb).withdraw(bnbOut);
        (bool ok,) = treasury.call{value: bnbOut}("");
        if (!ok) revert PayoutFailed();
        emit TaxSwapped(amount, bnbOut);
    }
}
