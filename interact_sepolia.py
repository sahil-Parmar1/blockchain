import json
import os
import time
from pathlib import Path

from dotenv import load_dotenv
from web3 import Web3

base_dir = Path(__file__).resolve().parent
load_dotenv(base_dir / ".env")

rpc_url = os.getenv("SEPOLIA_RPC_URL", "").strip()
chain_id = int(os.getenv("SEPOLIA_CHAIN_ID", "11155111").strip())
my_address_raw = os.getenv("SEPOLIA_MY_ADDRESS", "").strip()
private_key = os.getenv("SEPOLIA_PRIVATE_KEY", "").strip()
contract_address_raw = os.getenv("SEPOLIA_CONTRACT_ADDRESS", "").strip()

sepolia_info_path = base_dir / "output" / "sepolia_deployment_info.json"
if not contract_address_raw and sepolia_info_path.exists():
    contract_address_raw = json.loads(sepolia_info_path.read_text(encoding="utf-8")).get(
        "contract_address", ""
    )

if "YOUR_" in my_address_raw or "YOUR_" in private_key or not contract_address_raw:
    raise ValueError(
        "Ensure SEPOLIA_MY_ADDRESS, SEPOLIA_PRIVATE_KEY, and deployed contract exist (run deploy_sepolia.py first)."
    )
if not private_key.startswith("0x"):
    raise ValueError("SEPOLIA_PRIVATE_KEY in .env MUST start with '0x'.")

w3 = Web3(Web3.HTTPProvider(rpc_url))
print("Connected to Sepolia:", w3.is_connected())
if not w3.is_connected():
    raise ConnectionError(f"Unable to connect to Sepolia RPC: {rpc_url}")

my_address = Web3.to_checksum_address(my_address_raw)
contract_address = Web3.to_checksum_address(contract_address_raw)

compiled_sol = json.loads((base_dir / "output" / "compiled_code.json").read_text(encoding="utf-8"))
abi = compiled_sol["contracts"]["SimpleStorage.sol"]["SimpleStorage"]["abi"]

simple_storage = w3.eth.contract(address=contract_address, abi=abi)

print("Contract Address:", contract_address)
print("Current Stored Value (.call):", simple_storage.functions.retrieve().call())

print("Building store(100) transaction on Sepolia...")
transaction = simple_storage.functions.store(100).build_transaction(
    {
        "chainId": chain_id,
        "from": my_address,
        "nonce": w3.eth.get_transaction_count(my_address, "pending"),
        "gasPrice": w3.eth.gas_price,
    }
)
signed_txn = w3.eth.account.sign_transaction(transaction, private_key=private_key)
tx_hash = w3.eth.send_raw_transaction(signed_txn.raw_transaction)
tx_hex = tx_hash.hex() if tx_hash.hex().startswith("0x") else "0x" + tx_hash.hex()

print("Transaction Hash:", tx_hex)
print("Waiting for confirmation...")
tx_receipt = w3.eth.wait_for_transaction_receipt(tx_hash)

print("Transaction Status:", tx_receipt.status)

# Wait briefly so load-balanced RPC nodes sync up to the mined block
updated_value = None
for _ in range(6):
    try:
        updated_value = simple_storage.functions.retrieve().call(
            block_identifier=tx_receipt.blockNumber
        )
        break
    except Exception:
        time.sleep(2)

if updated_value is None:
    updated_value = simple_storage.functions.retrieve().call()

print("Updated Stored Value (.call):", updated_value)
print("Etherscan:", f"https://sepolia.etherscan.io/tx/{tx_hex}")
