import json
import os
from pathlib import Path

from dotenv import load_dotenv
from web3 import Web3

base_dir = Path(__file__).resolve().parent
load_dotenv(base_dir / ".env")

rpc_url = os.getenv("CLI_RPC_URL", "http://127.0.0.1:8546").strip()
my_address_raw = os.getenv("CLI_MY_ADDRESS", "").strip()
if not my_address_raw or "YOUR_" in my_address_raw:
    raise ValueError("Set CLI_MY_ADDRESS in Practical_10/.env.")

cli_info_path = base_dir / "output" / "cli_deployment_info.json"
if not cli_info_path.exists():
    raise FileNotFoundError("Run deploy_cli.py first to deploy on Ganache CLI.")

contract_address = Web3.to_checksum_address(
    json.loads(cli_info_path.read_text(encoding="utf-8"))["contract_address"]
)
my_address = Web3.to_checksum_address(my_address_raw)

w3 = Web3(Web3.HTTPProvider(rpc_url))
print("Connected to Ganache CLI:", w3.is_connected())
if not w3.is_connected():
    raise ConnectionError(f"Cannot connect to Ganache CLI at {rpc_url}.")

compiled_sol = json.loads((base_dir / "output" / "compiled_code.json").read_text(encoding="utf-8"))
abi = compiled_sol["contracts"]["SimpleStorage.sol"]["SimpleStorage"]["abi"]

simple_storage = w3.eth.contract(address=contract_address, abi=abi)

print("Contract Address:", contract_address)
print("Current Stored Value (.call):", simple_storage.functions.retrieve().call())

print("Updating Stored Value to 100 (.transact)...")
tx_hash = simple_storage.functions.store(100).transact({"from": my_address})
tx_receipt = w3.eth.wait_for_transaction_receipt(tx_hash)

print("Transaction Status:", tx_receipt.status)
print("Updated Stored Value (.call):", simple_storage.functions.retrieve().call())
