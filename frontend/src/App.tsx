import { useState, useEffect } from 'react';
import { useWeb3 } from './utils/Web3Context';
import './App.css';

function App() {
  const { 
    connectWallet, 
    address, 
    profileContract,
    tokenContract,
    feedContract,
    createProfile,
    createPost
  } = useWeb3();
  
  const [handle, setHandle] = useState('');
  const [postContent, setPostContent] = useState('');
  const [stakeAmount, setStakeAmount] = useState(10);
  const [profileExists, setProfileExists] = useState(false);
  const [tokenBalance, setTokenBalance] = useState(0);
  const [feed, setFeed] = useState<any[]>([]);
  
  // Check if user has a profile
  useEffect(() => {
    const checkProfile = async () => {
      if (address && profileContract) {
        const profileId = await profileContract.addressToTokenId(address);
        setProfileExists(profileId.gt(0));
      }
    };
    
    checkProfile();
  }, [address, profileContract]);
  
  // Fetch token balance
  useEffect(() => {
    const fetchBalance = async () => {
      if (address && tokenContract) {
        const balance = await tokenContract.balanceOf(address);
        setTokenBalance(parseFloat(ethers.utils.formatEther(balance)));
      }
    };
    
    fetchBalance();
  }, [address, tokenContract]);
  
  // Load feed
  useEffect(() => {
    const loadFeed = async () => {
      if (feedContract) {
        const postCount = await feedContract.getPostCount();
        const posts = [];
        
        for (let i = 0; i < postCount; i++) {
          const post = await feedContract.posts(i);
          if (!post.removed) {
            posts.push({
              id: i,
              profileId: post.profileId,
              contentHash: post.contentHash,
              stakeAmount: parseFloat(ethers.utils.formatEther(post.stakeAmount)),
              upvotes: post.upvotes,
              downvotes: post.downvotes
            });
          }
        }
        
        setFeed(posts);
      }
    };
    
    loadFeed();
  }, [feedContract]);
  
  const handleCreateProfile = async () => {
    if (handle.trim() === '') return;
    await createProfile(handle);
    setProfileExists(true);
  };
  
  const handleCreatePost = async () => {
    if (postContent.trim() === '') return;
    await createPost(postContent, stakeAmount);
    setPostContent('');
  };
  
  return (
    <div className="app">
      <header>
        <h1>DecentraFeed</h1>
        <div className="wallet-section">
          {address ? (
            <>
              <span>{address.slice(0, 6)}...{address.slice(-4)}</span>
              <span>ATTN: {tokenBalance.toFixed(2)}</span>
            </>
          ) : (
            <button onClick={connectWallet}>Connect Wallet</button>
          )}
        </div>
      </header>
      
      <main>
        {!profileExists ? (
          <div className="profile-creation">
            <h2>Create Your Profile</h2>
            <input
              type="text"
              placeholder="Choose a handle"
              value={handle}
              onChange={(e) => setHandle(e.target.value)}
            />
            <button onClick={handleCreateProfile}>Create Profile</button>
          </div>
        ) : (
          <>
            <div className="post-creation">
              <textarea
                placeholder="What's on your mind?"
                value={postContent}
                onChange={(e) => setPostContent(e.target.value)}
              />
              <div className="post-actions">
                <input
                  type="range"
                  min="1"
                  max="100"
                  value={stakeAmount}
                  onChange={(e) => setStakeAmount(Number(e.target.value))}
                />
                <span>Stake: {stakeAmount} ATTN</span>
                <button onClick={handleCreatePost}>Post</button>
              </div>
            </div>
            
            <div className="feed">
              {feed.map(post => (
                <div key={post.id} className="post">
                  <div className="post-header">
                    <span>Profile #{post.profileId}</span>
                    <span>🔥 {post.stakeAmount} ATTN</span>
                  </div>
                  <div className="post-content">
                    {post.contentHash} {/* In real app, fetch from IPFS */}
                  </div>
                  <div className="post-actions">
                    <button>👍 ({post.upvotes})</button>
                    <button>👎 ({post.downvotes})</button>
                  </div>
                </div>
              ))}
            </div>
          </>
        )}
      </main>
    </div>
  );
}

export default App;