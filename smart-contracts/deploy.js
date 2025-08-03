const hre = require("hardhat");

async function main() {
  // Deploy DecentraProfile
  const DecentraProfile = await hre.ethers.getContractFactory("DecentraProfile");
  const profile = await DecentraProfile.deploy();
  await profile.deployed();
  console.log("DecentraProfile deployed to:", profile.address);

  // Deploy AttentionToken
  const AttentionToken = await hre.ethers.getContractFactory("AttentionToken");
  const token = await AttentionToken.deploy();
  await token.deployed();
  console.log("AttentionToken deployed to:", token.address);

  // Deploy DecentraFeed
  const DecentraFeed = await hre.ethers.getContractFactory("DecentraFeed");
  const feed = await DecentraFeed.deploy(profile.address, token.address);
  await feed.deployed();
  console.log("DecentraFeed deployed to:", feed.address);

  // Configure contracts
  await profile.setSocialContract(feed.address);
  await token.setSocialContract(feed.address);
  console.log("Contracts configured");

  // Save addresses to config file
  const fs = require("fs");
  const config = {
    profileAddress: profile.address,
    tokenAddress: token.address,
    feedAddress: feed.address,
    network: hre.network.name
  };
  fs.writeFileSync("deployment.json", JSON.stringify(config, null, 2));
  console.log("Deployment info saved to deployment.json");

  // Verify contracts
  if (hre.network.name !== "hardhat") {
    console.log("Verifying contracts...");
    await hre.run("verify:verify", {
      address: profile.address,
      constructorArguments: [],
    });
    await hre.run("verify:verify", {
      address: token.address,
      constructorArguments: [],
    });
    await hre.run("verify:verify", {
      address: feed.address,
      constructorArguments: [profile.address, token.address],
    });
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});