import json, urllib.request

RPCS = ["https://bsc-dataseed1.bnbchain.org", "https://bsc-dataseed.binance.org"]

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
WBNB = "0xbb4CdB9CBd36B01bD1cBaEBF2De08d9173bc095c"
ROUTER = "0x10ED43C718714eb63d5aA57B78B54704E256024E"

def amounts_out(amount_in, path):
    # correct ABI: offset to dynamic array = 0x40
    data = "0xd06ca61f" + format(amount_in,'064x') + format(0x40,'064x') + format(len(path),'064x')
    for a in path:
        data += "0"*24 + a[2:].lower()
    out = call(ROUTER, data)
    if not out: return None
    return [u256(out[i:i+64]) for i in range(2, len(out), 64)]

# control: 0.01 WBNB -> USDT
c = amounts_out(int(0.01*1e18), [WBNB, USDT])
print("CONTROL 0.01 WBNB -> USDT:", [x/1e18 for x in c] if c else None)

# sell 1 share tokens (after 2% tax, 1,444,548 reach pair)
s1 = amounts_out(int(1474029*0.98*1e18), [TOKEN, USDT])
print("SELL 1 share -> USDT:", [x/1e18 for x in s1] if s1 else None)
# sell 10 shares at once
s10 = amounts_out(int(14740290*0.98*1e18), [TOKEN, USDT])
print("SELL 10 shares -> USDT:", [x/1e18 for x in s10] if s10 else None)
# buy with 3.7 USDT
b1 = amounts_out(int(3.7*1e18), [USDT, TOKEN])
print("BUY 3.7 USDT -> JAGENT pre-tax:", [x/1e18 for x in b1] if b1 else None)
# fresh reserves for reference
res = call("0xE6efCdEf2b720d1eca2b69eDB7ef357725680BEa", "0x0902f1ac")
r0 = u256(res[2:66]); r1 = u256(res[66:130])
print("reserves now USDT:", r0/1e18, "JAGENT:", r1/1e18, "price:", r0/r1)
# payer USDT balance
pb = call(USDT, "0x70a08231" + "0"*24 + "d12c402c080b2E43E7Cc044e69af17a4c9AdbF1A".lower())
print("invite payer USDT balance:", u256(pb)/1e18 if pb else None)
# izero USDT balance (referrer)
iz = call(USDT, "0x70a08231" + "0"*24 + "e10a2432d9c4bcde9e896c0a0beaf36d674e946c")
print("izero USDT balance:", u256(iz)/1e18 if iz else None)
