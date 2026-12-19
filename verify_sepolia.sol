import os
from pathlib import Path

from dotenv import load_dotenv
from web3 import Web3

base_dir = Path(__file__).resolve().parent
load_dotenv(base_dir / ".env")

rpc_url = os.getenv("SEPOLIA_RPC_URL", "").strip()
chain_id_raw = os.getenv("SEPOLIA_CHAIN_ID", "11155111").strip()
my_address_raw = os.getenv("SEPOLIA_MY_ADDRESS", "").strip()

if not rpc_url or not my_address_raw or "YOUR_" in my_address_raw:
    raise ValueError("Please set SEPOLIA_RPC_URL and SEPOLIA_MY_ADDRESS in Practical_10/.env.")

chain_id = int(chain_id_raw)
my_address = Web3.to_checksum_address(my_address_raw)

w3 = Web3(Web3.HTTPProvider(rpc_url))
print("Connected:", w3.is_connected())
if not w3.is_connected():
    raise ConnectionError(f"Unable to connect to Sepolia RPC: {rpc_url}")

print("Chain ID:", w3.eth.chain_id, f"(expected {chain_id})")
print("Latest Block:", w3.eth.block_number)

balance_wei = w3.eth.get_balance(my_address)
balance_eth = w3.from_wei(balance_wei, "ether")
print("Wallet Address:", my_address)
print("Wallet Balance:", balance_eth, "Sepolia ETH")
