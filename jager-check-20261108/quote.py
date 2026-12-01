import json, urllib.request
from Crypto.Hash import keccak

RPCS = ["https://bsc-dataseed1.bnbchain.org", "https://bsc-dataseed2.bnbchain.org", "https://bsc-dataseed.binance.org"]

def rpc(method, params):
    payload = json.dumps({"jsonrpc":"2.0","id":1,"method":method,"params":params}).encode()
    for url in RPCS:
        try:
            req = urllib.request.Request(url, data=payload, headers={"Content-Type":"application/json"})
            with urllib.request.urlopen(req, timeout=25) as r:
                d = json.load(r)
                if "result" in d: return d["result"]
                print(url, "error:", d.get("error"))
        except Exception as e:
            print(url, "fail:", e)
    return None

def call(to, data):
    return rpc("eth_call", [{"to": to, "data": data}, "latest"])

def u256(h): return int(h,16) if h else 0

TOKEN = "0x8e6442663A4F8C50b6132c68d42A30E7DFE4Ae15"
USDT = "0x55d398326f99059fF775485246999027B3197955"
ROUTER = "0x10ED43C718714eb63d5aA57B78B54704E256024E"

# sell 1 share: 1,474,029 tokens, 2% sell tax -> 1,444,548.42 reach pair
amt_in = int(1474029 * 0.98 * 1e18)
data = "0xd06ca61f" + format(amt_in,'064x') + format(0x80,'064x') + format(2,'064x') + "0"*24 + TOKEN[2:].lower() + "0"*24 + USDT[2:].lower()
out = call(ROUTER, data)
print("sell-quote raw:", out)
if out:
    amts = [u256(out[i:i+64]) for i in range(2, len(out), 64)]
    print("sell 1 share tokens -> USDT out:", amts[-1]/1e18, "amounts:", [a/1e18 for a in amts])

# sell 10 shares at once: 14,740,290 tokens -> 98%
amt_in10 = int(14740290 * 0.98 * 1e18)
data10 = "0xd06ca61f" + format(amt_in10,'064x') + format(0x80,'064x') + format(2,'064x') + "0"*24 + TOKEN[2:].lower() + "0"*24 + USDT[2:].lower()
out10 = call(ROUTER, data10)
if out10:
    amts10 = [u256(out10[i:i+64]) for i in range(2, len(out10), 64)]
    print("sell 10 shares tokens -> USDT out:", amts10[-1]/1e18)

# buy quote: 3.7 USDT -> tokens (before 1% buy tax)
amt_usdt = int(3.7*1e18)
data2 = "0xd06ca61f" + format(amt_usdt,'064x') + format(0x80,'064x') + format(2,'064x') + "0"*24 + USDT[2:].lower() + "0"*24 + TOKEN[2:].lower()
out2 = call(ROUTER, data2)
if out2:
    amts2 = [u256(out2[i:i+64]) for i in range(2, len(out2), 64)]
    print("buy with 3.7 USDT -> JAGENT (pre-tax):", amts2[-1]/1e18, " after 1% buy tax:", amts2[-1]*0.99/1e18)

# manual AMM check for sell of 1 share
rU = 335464.7394895501; rT = 132486371861.7654
ai = 1474029*0.98
aiw = ai*9975
outm = aiw*rU/(rT*10000+aiw)
print("manual AMM sell 1 share -> USDT:", outm)
ai10 = 14740290*0.98
aiw10 = ai10*9975
outm10 = aiw10*rU/(rT*10000+aiw10)
print("manual AMM sell 10 shares -> USDT:", outm10)
# mint value check: userT = pay * t * 10000 / (u * 9900)
userT = 3.7 * rT * 10000 / (rU * 9900)
print("mint userT for 1 share (formula):", userT, " value at pool price USDT:", userT * rU/rT)
# dead balance + mint contract token balance for circulating
MINT = "0x3643A907f875fA9B740e1C0747E91b5aA5222aB8"
DEAD = "0x000000000000000000000000000000000000dEaD"
for label, addr in [("DEAD", DEAD), ("mint contract", MINT), ("pair", "0xE6efCdEf2b720d1eca2b69eDB7ef357725680BEa")]:
    b = call(TOKEN, "0x70a08231" + "0"*24 + addr[2:].lower())
    print("JAGENT balance", label, ":", u256(b)/1e18 if b else None)
# treasury USDT balance
tb = call(USDT, "0x70a08231" + "0"*24 + "6d97cdf595583343cf8730059420d50dfa8f061d")
print("treasury USDT balance:", u256(tb)/1e18 if tb else None)
# mint contract USDT balance
mb = call(USDT, "0x70a08231" + "0"*24 + MINT[2:].lower())
print("mint contract USDT balance:", u256(mb)/1e18 if mb else None)
