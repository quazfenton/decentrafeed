import tensorflow as tf
import numpy as np
import json
import requests
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric import padding
from cryptography.hazmat.primitives import hashes
from web3 import Web3
import os
from dotenv import load_dotenv

# Load environment variables
load_dotenv()

# Initialize Web3 connection
INFURA_URL = os.getenv('INFURA_URL')
CONTRACT_ADDRESS = os.getenv('FEDERATION_CONTRACT')
PRIVATE_KEY = os.getenv('PRIVATE_KEY')
w3 = Web3(Web3.HTTPProvider(INFURA_URL))

# Global model
global_model = tf.keras.models.load_model('global_model.h5')

def aggregate_updates(updates):
    """Aggregate model updates using FedAvg algorithm"""
    total_samples = sum([num_samples for _, num_samples in updates])
    
    # Initialize averaged weights
    averaged_weights = []
    for weights_list in zip(*[weights for weights, _ in updates]):
        averaged_weights.append(
            np.sum([w * num_samples for w, num_samples in zip(weights_list, [s for _, s in updates])], axis=0) / total_samples
        )
    
    return averaged_weights

def fetch_updates_from_blockchain():
    """Fetch encrypted model updates from blockchain"""
    # In production: Get contract ABI and call functions
    updates = []
    
    # Mock: Simulate fetching 5 updates
    for i in range(5):
        # This would actually decrypt with private key
        update_data = {
            'weights': [np.random.rand(100, 256).tolist() for _ in range(5)],
            'num_samples': 1000
        }
        updates.append((
            [np.array(layer) for layer in update_data['weights']],
            update_data['num_samples']
        ))
    
    return updates

def apply_differential_privacy(weights, epsilon=0.5):
    """Add differential privacy noise to model weights"""
    noisy_weights = []
    for w in weights:
        sensitivity = 1.0  # Adjust based on clipping
        noise = np.random.laplace(0, sensitivity / epsilon, w.shape)
        noisy_weights.append(w + noise)
    return noisy_weights

def federated_learning_round():
    """Perform one round of federated learning"""
    print("Starting federated learning round...")
    
    # Fetch encrypted updates from blockchain
    updates = fetch_updates_from_blockchain()
    print(f"Fetched {len(updates)} updates")
    
    # Aggregate updates
    averaged_weights = aggregate_updates(updates)
    
    # Apply differential privacy
    private_weights = apply_differential_privacy(averaged_weights)
    
    # Update global model
    global_model.set_weights(private_weights)
    global_model.save('global_model.h5')
    
    # Distribute new global model
    # In production: Upload to IPFS and update blockchain
    print("Global model updated and distributed")
    
    return global_model

def submit_update(weights_update, num_samples):
    """Submit a local model update to the federation"""
    # Serialize weights
    serialized_weights = [w.tolist() for w in weights_update]
    
    # Encrypt update (in production)
    # This would use the federation's public key
    update_data = json.dumps({
        'weights': serialized_weights,
        'num_samples': num_samples
    })
    
    # Submit to blockchain
    # Mock: Just print the hash
    print(f"Submitted update with {num_samples} samples")
    return "0x1234567890abcdef"

if __name__ == "__main__":
    # Run federated learning every 24 hours
    federated_learning_round()