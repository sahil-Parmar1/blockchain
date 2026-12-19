import json
import os
from pathlib import Path

from dotenv import load_dotenv
from solcx import compile_standard, install_solc
from web3 import Web3

base_dir = Path(__file__).resolve().parent
load_dotenv(base_dir / ".env")

# 1. Read & compile SimpleStorage.sol
simple_storage_file = (base_dir / "contracts" / "SimpleStorage.sol").read_text(encoding="utf-8")

print("Installing/verifying Solidity Compiler 0.6.0...")
install_solc("0.6.0")

compiled_sol = compile_standard(
    {
        "language": "Solidity",
        "sources": {"SimpleStorage.sol": {"content": simple_storage_file}},
        "settings": {
            "outputSelection": {
                "*": {"*": ["abi", "metadata", "evm.bytecode", "evm.bytecode.sourceMap"]}
            }
        },
    },
    solc_version="0.6.0",
)

output_dir = base_dir / "output"
output_dir.mkdir(parents=True, exist_ok=True)
(output_dir / "compiled_code.json").write_text(json.dumps(compiled_sol, indent=4), encoding="utf-8")

abi = compiled_sol["contracts"]["SimpleStorage.sol"]["SimpleStorage"]["abi"]
bytecode = compiled_sol["contracts"]["SimpleStorage.sol"]["SimpleStorage"]["evm"]["bytecode"]["object"]

# 2. Load Sepolia settings
rpc_url = os.getenv("SEPOLIA_RPC_URL", "").strip()
chain_id = int(os.getenv("SEPOLIA_CHAIN_ID", "11155111").strip())
my_address_raw = os.getenv("SEPOLIA_MY_ADDRESS", "").strip()
private_key = os.getenv("SEPOLIA_PRIVATE_KEY", "").strip()

if "YOUR_" in my_address_raw or "YOUR_" in private_key or not my_address_raw or not private_key:
    raise ValueError("Please update SEPOLIA_MY_ADDRESS and SEPOLIA_PRIVATE_KEY in Practical_10/.env.")
if not private_key.startswith("0x"):
    raise ValueError("SEPOLIA_PRIVATE_KEY in .env MUST start with '0x'.")

my_address = Web3.to_checksum_address(my_address_raw)
w3 = Web3(Web3.HTTPProvider(rpc_url))

print("\n========== SEPOLIA CONNECTION ==========")
print("Connected:", w3.is_connected())
if not w3.is_connected():
    raise ConnectionError(f"Unable to connect to Sepolia RPC: {rpc_url}")
print("Chain ID:", w3.eth.chain_id)

# 3. Build, sign, and send deployment transaction
SimpleStorage = w3.eth.contract(abi=abi, bytecode=bytecode)
nonce = w3.eth.get_transaction_count(my_address)

transaction = SimpleStorage.constructor().build_transaction(
    {
        "chainId": chain_id,
        "gasPrice": w3.eth.gas_price,
        "from": my_address,
        "nonce": nonce,
    }
)
signed_txn = w3.eth.account.sign_transaction(transaction, private_key=private_key)

print("Deploying SimpleStorage to Sepolia...")
tx_hash = w3.eth.send_raw_transaction(signed_txn.raw_transaction)
tx_hex = tx_hash.hex() if tx_hash.hex().startswith("0x") else "0x" + tx_hash.hex()
print("Transaction Hash:", tx_hex)
print("Waiting for confirmation...")

tx_receipt = w3.eth.wait_for_transaction_receipt(tx_hash)
print("Transaction Status:", tx_receipt.status)

if tx_receipt.status != 1:
    raise RuntimeError("Sepolia deployment transaction failed!")

print("Contract deployed at:", tx_receipt.contractAddress)
print("Etherscan:", f"https://sepolia.etherscan.io/tx/{tx_hex}")

(output_dir / "sepolia_deployment_info.json").write_text(
    json.dumps(
        {
            "rpc_url": rpc_url,
            "chain_id": w3.eth.chain_id,
            "contract_address": tx_receipt.contractAddress,
            "deployment_tx_hash": tx_hex,
            "block_number": tx_receipt.blockNumber,
        },
        indent=4,
    ),
    encoding="utf-8",
)
