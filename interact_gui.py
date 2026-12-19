import json
import os
from pathlib import Path

from dotenv import load_dotenv
from web3 import Web3

base_dir = Path(__file__).resolve().parent
pr9_dir = base_dir.parent / "Practical_9"

# Load Practical_10/.env first, then Practical_9/.env as fallback for GUI settings
load_dotenv(base_dir / ".env")
if (pr9_dir / ".env").exists():
    load_dotenv(pr9_dir / ".env", override=False)

rpc_url = os.getenv("GUI_RPC_URL") or os.getenv("RPC_URL") or "http://127.0.0.1:7545"

my_address_raw = os.getenv("GUI_MY_ADDRESS", "").strip()
if not my_address_raw or "YOUR_" in my_address_raw:
    my_address_raw = os.getenv("MY_ADDRESS", "").strip()

contract_address_raw = os.getenv("GUI_CONTRACT_ADDRESS", "").strip()
if (not contract_address_raw or "YOUR_" in contract_address_raw) and (
    pr9_dir / "output" / "deployment_info.json"
).exists():
    info = json.loads((pr9_dir / "output" / "deployment_info.json").read_text(encoding="utf-8"))
    contract_address_raw = info.get("contract_address", "")

if not my_address_raw or "YOUR_" in my_address_raw or not contract_address_raw:
    raise ValueError("Set GUI_MY_ADDRESS and GUI_CONTRACT_ADDRESS in .env (or run Practical 9 first).")

w3 = Web3(Web3.HTTPProvider(rpc_url))
print("Connected to Ganache GUI:", w3.is_connected())
if not w3.is_connected():
    raise ConnectionError(f"Cannot connect to Ganache GUI at {rpc_url}. Make sure Ganache GUI is running.")

contract_address = Web3.to_checksum_address(contract_address_raw)
my_address = Web3.to_checksum_address(my_address_raw)

compiled_sol = json.loads((base_dir / "output" / "compiled_code.json").read_text(encoding="utf-8"))
abi = compiled_sol["contracts"]["SimpleStorage.sol"]["SimpleStorage"]["abi"]

# Create contract instance from existing address + ABI (no redeployment)
simple_storage = w3.eth.contract(address=contract_address, abi=abi)

print("Contract Address:", contract_address)
print("Current Stored Value (.call):", simple_storage.functions.retrieve().call())

print("Updating Stored Value to 25 (.transact)...")
tx_hash = simple_storage.functions.store(25).transact({"from": my_address})
tx_receipt = w3.eth.wait_for_transaction_receipt(tx_hash)

print("Transaction Hash:", tx_hash.hex())
print("Transaction Status:", tx_receipt.status)
print("Updated Stored Value (.call):", simple_storage.functions.retrieve().call())
