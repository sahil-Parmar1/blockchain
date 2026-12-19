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

# 2. Load Ganache CLI settings
rpc_url = os.getenv("CLI_RPC_URL", "http://127.0.0.1:8546").strip()
chain_id = int(os.getenv("CLI_CHAIN_ID", "1337").strip())
my_address_raw = os.getenv("CLI_MY_ADDRESS", "").strip()
private_key = os.getenv("CLI_PRIVATE_KEY", "").strip()

if "YOUR_" in my_address_raw or "YOUR_" in private_key or not my_address_raw or not private_key:
    raise ValueError("Please update CLI_MY_ADDRESS and CLI_PRIVATE_KEY in Practical_10/.env.")
if not private_key.startswith("0x"):
    raise ValueError("CLI_PRIVATE_KEY in .env MUST start with '0x'.")

my_address = Web3.to_checksum_address(my_address_raw)
w3 = Web3(Web3.HTTPProvider(rpc_url))

print("\n========== GANACHE CLI CONNECTION ==========")
print("Connected:", w3.is_connected())
if not w3.is_connected():
    raise ConnectionError(f"Cannot connect to Ganache CLI at {rpc_url}. Start Ganache CLI first.")
print("Chain ID:", w3.eth.chain_id)

# 3. Build, sign, and deploy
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

print("Deploying contract to Ganache CLI...")
tx_hash = w3.eth.send_raw_transaction(signed_txn.raw_transaction)
tx_receipt = w3.eth.wait_for_transaction_receipt(tx_hash)

print("Deployment Status:", tx_receipt.status)
print("Contract deployed at:", tx_receipt.contractAddress)

(output_dir / "cli_deployment_info.json").write_text(
    json.dumps(
        {
            "rpc_url": rpc_url,
            "chain_id": w3.eth.chain_id,
            "contract_address": tx_receipt.contractAddress,
            "deployment_tx_hash": tx_hash.hex(),
        },
        indent=4,
    ),
    encoding="utf-8",
)

# 4. Read initial value and update to 50
simple_storage = w3.eth.contract(address=tx_receipt.contractAddress, abi=abi)
print("Initial Stored Value:", simple_storage.functions.retrieve().call())

tx2 = simple_storage.functions.store(50).transact({"from": my_address})
tx2_receipt = w3.eth.wait_for_transaction_receipt(tx2)
print("Update Status:", tx2_receipt.status)
print("Updated Stored Value:", simple_storage.functions.retrieve().call())
