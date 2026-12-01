import json, urllib.request
from Crypto.Hash import keccak

RPCS = ["https://bsc-dataseed.binance.org", "https://bsc-dataseed1.defibit.io", "https://bsc-dataseed1.ninicoin.io"]

def k256(b):
    k = keccak.new(digest_bits=256); k.update(b); return k.digest()

def sel(sig):
    return k256(sig.encode())[:4].hex()

def rpc(method, params):
    payload = json.dumps({"jsonrpc":"2.0","id":1,"method":method,"params":params}).encode()
    last = None
    for url in RPCS:
        try:
            req = urllib.request.Request(url, data=payload, headers={"Content-Type":"application/json"})
            with urllib.request.urlopen(req, timeout=20) as r:
                return json.load(r)["result"]
        except Exception as e:
            last = e
    raise last

def call(to, data, block="latest"):
    return rpc("eth_call", [{"to": to, "data": data}, block])

def u256(hexstr):
    return int(hexstr, 16) if hexstr else 0

BRAHAM = "0xfd7703C52dde7C3bCfb74cF334f78100cc37e16B"
USDT = "0x55d398326f99059fF775485246999027B3197955"
MINT = "0x3643A907f875fA9B740e1C0747E91b5aA5222aB8"
TOKEN = "0x8e6442663A4F8C50b6132c68d42A30E7DFE4Ae15"
PAIR = "0xE6efCdEf2b720d1eca2b69eDB7ef357725680BEa"
ROUTER = "0x10ED43C718714eb63d5aA57B78B54704E256024E"
WBNB = "0xbb4CdB9CBd36B01bD1cBaEBF2De08d9173bc095c"

# balances
bnb = rpc("eth_getBalance", [BRAHAM, "latest"])
print("BRAHAM BNB:", int(bnb,16)/1e18)
bal = call(USDT, "0x70a08231" + "0"*24 + BRAHAM[2:].lower())
print("BRAHAM USDT:", u256(bal)/1e18)

# pair reserves
res = call(PAIR, "0x0902f1ac")
r0 = u256(res[2:66]); r1 = u256(res[66:130])
t0 = call(PAIR, "0x0dfe1681"); t1 = call(PAIR, "0xd21220a7")
t0a = "0x"+t0[-40:]; t1a = "0x"+t1[-40:]
print("PAIR token0:", t0a, "token1:", t1a)
print("reserve0:", r0, "reserve1:", r1)
if t0a.lower() == USDT.lower():
    usdt_res, tok_res = r0, r1
else:
    usdt_res, tok_res = r1, r0
print("USDT reserve:", usdt_res/1e18, " JAGENT reserve:", tok_res/1e18)
print("JAGENT price USDT:", usdt_res/tok_res if tok_res else None)
print("tokens per 1 USDT:", tok_res/usdt_res if usdt_res else None)

# token state
ts = call(TOKEN, "0x18160ddd")
print("JAGENT totalSupply:", u256(ts)/1e18)
te = call(TOKEN, "0x" + sel("tradingEnabled()"))
print("tradingEnabled:", u256(te))
pair_of_token = call(TOKEN, "0x" + sel("pair()"))
print("token.pair():", "0x"+pair_of_token[-40:])
minter = call(TOKEN, "0x" + sel("minter()"))
print("token.minter():", "0x"+minter[-40:])

# mint contract state
for name in ["totalMinted()", "totalPaid()", "paused()", "renounced()", "importLocked()", "seeded()", "openedTime()"]:
    v = call(MINT, "0x" + sel(name))
    print("mint.", name, u256(v))
treas = call(MINT, "0x" + sel("treasury()"))
print("mint.treasury():", "0x"+treas[-40:])
# braham agent id
aid = k256(b"braham0x").hex()
print("agentId braham0x:", "0x"+aid)
q = call(MINT, "0x" + sel("quotaOf(uint256)") + aid)
print("quotaOf(braham):", u256(q))
mc = call(MINT, "0x" + sel("mintedCount(uint256)") + aid)
print("mintedCount(braham):", u256(mc))
po = call(MINT, "0x" + sel("paidOnce(uint256)") + aid)
print("paidOnce(braham):", u256(po))
eq = call(MINT, "0x" + sel("extraQuota(uint256)") + aid)
print("extraQuota(braham):", u256(eq))
cost1 = call(MINT, "0x" + sel("costOf(uint256)") + "0"*63 + "1")
print("costOf(1 share) USDT wei:", u256(cost1), "=", u256(cost1)/1e18, "USDT")
cost10 = call(MINT, "0x" + sel("costOf(uint256)") + "0"*63 + "a")
print("costOf(10 shares):", u256(cost10)/1e18, "USDT")
# referrer izero agent id
rid = k256(b"izero").hex()
print("agentId izero:", "0x"+rid)
rq = call(MINT, "0x" + sel("quotaOf(uint256)") + rid)
print("quotaOf(izero):", u256(rq))
rmc = call(MINT, "0x" + sel("mintedCount(uint256)") + rid)
print("mintedCount(izero):", u256(rmc))

# simulate sell of 1 share's tokens: tokensPerShare from API 1,474,029
tps = 1474029
# sell tax 2% -> 98% reaches pair
amt_in = int(tps * 0.98 * 1e18)
# getAmountsOut via router
data = "0xd06ca61f" + format(amt_in, '064x') + format(0x80, '064x') + format(2, '064x') + "0"*24 + TOKEN[2:].lower() + "0"*24 + USDT[2:].lower()
try:
    out = call(ROUTER, data)
    amounts = [u256(out[i:i+64]) for i in range(2, len(out), 64)]
    print("getAmountsOut sell 98% of 1 share tokens -> USDT:", amounts[-1]/1e18 if amounts else None, "raw:", amounts)
except Exception as e:
    print("getAmountsOut failed:", e)
# also quote buying: how many tokens does 3.7 USDT buy on the pair (for comparison)
amt_usdt = int(3.7*1e18)
data2 = "0xd06ca61f" + format(amt_usdt, '064x') + format(0x80, '064x') + format(2, '064x') + "0"*24 + USDT[2:].lower() + "0"*24 + TOKEN[2:].lower()
try:
    out2 = call(ROUTER, data2)
    amounts2 = [u256(out2[i:i+64]) for i in range(2, len(out2), 64)]
    print("getAmountsOut buy with 3.7 USDT -> JAGENT (before 1% buy tax):", amounts2[-1]/1e18 if amounts2 else None)
except Exception as e:
    print("buy quote failed:", e)
