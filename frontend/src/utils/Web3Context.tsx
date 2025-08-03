import { createContext, useContext, useEffect, useState } from 'react';
import { ethers } from 'ethers';
import { AttentionToken__factory, DecentraFeed__factory, DecentraProfile__factory } from '../contracts';
import { generateProof, verifyProof } from 'snarkjs';

// Contract addresses (replace with actual deployed addresses)
const PROFILE_CONTRACT = "0x...";
const TOKEN_CONTRACT = "0x...";
const FEED_CONTRACT = "0x...";

type Web3ContextType = {
  provider: ethers.providers.Web3Provider | null;
  signer: ethers.Signer | null;
  address: string | null;
  profileContract: any;
  tokenContract: any;
  feedContract: any;
  connectWallet: () => Promise<void>;
  createProfile: (handle: string) => Promise<void>;
  createPost: (content: string, stakeAmount: number) => Promise<void>;
  unlockPrivatePost: (postId: number, proof: any) => Promise<string>;
};

const Web3Context = createContext<Web3ContextType>({} as Web3ContextType);

export function Web3Provider({ children }: { children: React.ReactNode }) {
  const [provider, setProvider] = useState<ethers.providers.Web3Provider | null>(null);
  const [signer, setSigner] = useState<ethers.Signer | null>(null);
  const [address, setAddress] = useState<string | null>(null);
  
  // Initialize contracts
  const profileContract = provider ? DecentraProfile__factory.connect(PROFILE_CONTRACT, provider) : null;
  const tokenContract = provider ? AttentionToken__factory.connect(TOKEN_CONTRACT, provider) : null;
  const feedContract = provider ? DecentraFeed__factory.connect(FEED_CONTRACT, provider) : null;

  const connectWallet = async () => {
    if (window.ethereum) {
      const provider = new ethers.providers.Web3Provider(window.ethereum);
      await provider.send("eth_requestAccounts", []);
      const signer = provider.getSigner();
      const address = await signer.getAddress();
      
      setProvider(provider);
      setSigner(signer);
      setAddress(address);
    } else {
      alert("Please install MetaMask!");
    }
  };

  const createProfile = async (handle: string) => {
    if (!signer || !feedContract) return;
    
    const tx = await feedContract.connect(signer).createProfile(handle);
    await tx.wait();
  };

  const createPost = async (content: string, stakeAmount: number) => {
    if (!signer || !feedContract || !tokenContract) return;
    
    // In production: Upload to IPFS and get hash
    const contentHash = "Qm..."; 
    
    // Approve token spending
    const approveTx = await tokenContract.connect(signer).approve(
      FEED_CONTRACT,
      ethers.utils.parseEther(stakeAmount.toString())
    );
    await approveTx.wait();
    
    // Create post
    const tx = await feedContract.connect(signer).createPost(
      contentHash,
      ethers.utils.parseEther(stakeAmount.toString())
    );
    await tx.wait();
  };

  const unlockPrivatePost = async (postId: number, proof: any) => {
    if (!signer || !feedContract) return "";
    
    // Verify proof on-chain
    const isValid = await feedContract.verifyPrivateAccess(
      postId,
      proof.a,
      proof.b,
      proof.c,
      proof.input
    );
    
    if (isValid) {
      // In production: Fetch decrypted content from IPFS
      return "Private content unlocked!";
    }
    return "Access denied";
  };

  return (
    <Web3Context.Provider value={{
      provider,
      signer,
      address,
      profileContract,
      tokenContract,
      feedContract,
      connectWallet,
      createProfile,
      createPost,
      unlockPrivatePost
    }}>
      {children}
    </Web3Context.Provider>
  );
}

export function useWeb3() {
  return useContext(Web3Context);
}