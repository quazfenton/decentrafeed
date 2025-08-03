import tensorflow as tf
import tensorflow_hub as hub
import numpy as np
import requests
import json
import os
from web3 import Web3
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

# Initialize Web3 connection
INFURA_URL = os.getenv('INFURA_URL')
CONTRACT_ADDRESS = os.getenv('CONTRACT_ADDRESS')
PRIVATE_KEY = os.getenv('PRIVATE_KEY')
w3 = Web3(Web3.HTTPProvider(INFURA_URL))

# Load contract ABI
with open('DecentraFeed.json') as f:
    contract_abi = json.load(f)
contract = w3.eth.contract(address=CONTRACT_ADDRESS, abi=contract_abi)

# Load BERT model for toxicity detection
model = hub.load('https://tfhub.dev/tensorflow/bert_en_uncased_L-12_H-768_A-12/3')

# Preprocessing functions
def preprocess_text(text):
    text = tf.convert_to_tensor([text])
    return text

def predict_toxicity(text):
    processed_text = preprocess_text(text)
    predictions = model(processed_text)
    return predictions.numpy()[0][0]  # Toxic probability

# IPFS interaction
def fetch_ipfs_content(ipfs_hash):
    ipfs_gateway = 'https://ipfs.io/ipfs/'
    response = requests.get(f"{ipfs_gateway}{ipfs_hash}")
    if response.status_code == 200:
        return response.text
    return None

# Blockchain interaction
def moderate_post(post_id, should_remove):
    nonce = w3.eth.get_transaction_count(w3.eth.default_account)
    tx = contract.functions.moderatePost(post_id, should_remove).build_transaction({
        'chainId': 4,  # Rinkeby
        'gas': 200000,
        'gasPrice': w3.to_wei('10', 'gwei'),
        'nonce': nonce
    })
    signed_tx = w3.eth.account.sign_transaction(tx, PRIVATE_KEY)
    tx_hash = w3.eth.send_raw_transaction(signed_tx.rawTransaction)
    return tx_hash.hex()

# Main moderation loop
def moderate_new_posts():
    # In production, this would listen for PostCreated events
    # For demo, we'll process all posts periodically
    post_count = contract.functions.getPostCount().call()
    
    for post_id in range(post_count):
        post = contract.functions.posts(post_id).call()
        if post[7]:  # Skip if already moderated
            continue
            
        content = fetch_ipfs_content(post[2])
        if not content:
            continue
            
        toxicity_score = predict_toxicity(content)
        should_remove = toxicity_score > 0.85
        
        if should_remove:
            tx_hash = moderate_post(post_id, True)
            print(f"Removed post {post_id} (toxicity: {toxicity_score:.2f}) - TX: {tx_hash}")
        elif toxicity_score > 0.65:
            # Flag for human review
            print(f"Post {post_id} needs human review (toxicity: {toxicity_score:.2f})")

if __name__ == "__main__":
    # Set account from private key
    w3.eth.default_account = w3.eth.account.from_key(PRIVATE_KEY).address
    moderate_new_posts()