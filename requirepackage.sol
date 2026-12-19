// py -m pip install web3 py-solc-x==2.1.0 python-dotenv==1.2.4
// py -c "from web3 import Web3; from solcx import compile_standard; from dotenv import load_dotenv; print('Python packages OK')"
// py -m pip show web3 py-solc-x python-dotenv
// pr9
// .env
// RPC_URL=http://127.0.0.1:7545
// CHAIN_ID=1337
// MY_ADDRESS=0xYOUR_GANACHE_GUI_ACCOUNT_ADDRESS
// PRIVATE_KEY=0xYOUR_GANACHE_GUI_PRIVATE_KEY
// verify ganche account 
// py -c "import os; from dotenv import load_dotenv; from web3 import Web3; load_dotenv(); w3=Web3(Web3.HTTPProvider(os.getenv('RPC_URL'))); a=Web3.to_checksum_address(os.getenv('MY_ADDRESS')); print('Connected:', w3.is_connected()); print('Chain ID:', w3.eth.chain_id); print('Balance:', w3.from_wei(w3.eth.get_balance(a), 'ether'), 'ETH')"
// py deploy.py
// pr10
// # Ganache GUI (optional overrides; defaults fall back to Practical_9)
// GUI_RPC_URL=http://127.0.0.1:7545
// GUI_MY_ADDRESS=YOUR_GUI_ACCOUNT_ADDRESS
// GUI_CONTRACT_ADDRESS=YOUR_GUI_CONTRACT_ADDRESS

// # Ganache CLI
// CLI_RPC_URL=http://127.0.0.1:8546
// CLI_CHAIN_ID=1337
// CLI_MY_ADDRESS=0x7be3f5FcC149BF6e6A3c2328949B22A8EA932a80
// CLI_PRIVATE_KEY=0xc3fe5571147f492b3a7a3663b83c101433076ce4f52bb3b06ca6584a926aa561

// # Sepolia Testnet
// SEPOLIA_RPC_URL=https://ethereum-sepolia-rpc.publicnode.com
// SEPOLIA_CHAIN_ID=11155111
// SEPOLIA_MY_ADDRESS=0xEBE016F82EbbE8EB41b6ad1D3E70A1eDFF653472
// SEPOLIA_PRIVATE_KEY=0xPIVATE_KEY_METAMASK
// SEPOLIA_CONTRACT_ADDRESS=

// py interact_gui.py (ganche gui)
// npm.cmd install --global ganache
// ganache.cmd --version
// ganache.cmd --server.port 8546 --chain.chainId 1337 (second terminal)
// py deploy_cli.py
// py interact_cli.py
// py verify_sepolia.py
// py deploy_sepolia.py
// py interact_sepolia.py
// pr11
// py -m pip install --user pipx
// py -m pipx ensurepath
// py -m pipx install eth-brownie
// $env:PATH += ";C:\Users\sahil\.local\bin"
// brownie --version
// brownie init
// brownie compile --all
// brownie networks modify development cmd=ganache
// brownie run scripts/deploy.py
// brownie networks modify sepolia host=https://ethereum-sepolia-rpc.publicnode.com
// brownie run scripts/deploy.py --network sepolia
// brownie run scripts/interact.py --network sepolia
// brownie run scripts/read_value.py --network sepolia

// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;
contracts requirepackage{}