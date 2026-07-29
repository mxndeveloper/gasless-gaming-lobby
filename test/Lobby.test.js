const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("Gasless Lobby (ERC-4337)", function () {
  let entryPoint, paymaster, lobby;
  let owner, player, paymasterSigner;
  let playerWallet;

  before(async function () {
    [owner, player, paymasterSigner] = await ethers.getSigners();

    // Deploy MockEntryPoint
    const EP = await ethers.getContractFactory("MockEntryPoint");
    entryPoint = await EP.deploy();

    // Deploy Paymaster
    const PM = await ethers.getContractFactory("GaslessPaymaster");
    paymaster = await PM.deploy(entryPoint.target, paymasterSigner.address);
    await owner.sendTransaction({
      to: paymaster.target,
      value: ethers.parseEther("2"),
    });

    // Deploy Lobby
    const LO = await ethers.getContractFactory("Lobby");
    lobby = await LO.deploy();

    // Deploy a MinimalAccount wallet directly for the player
    const MA = await ethers.getContractFactory("MinimalAccount");
    playerWallet = await MA.deploy(player.address);
    await playerWallet.waitForDeployment();
  });

  it("should let the player join the lobby without paying gas", async function () {
    const playerWalletAddress = playerWallet.target;

    // Encode lobby.join()
    const lobbyIface = new ethers.Interface(["function join()"]);
    const joinCallData = lobbyIface.encodeFunctionData("join");

    // Wrap into executeCall
    const accountIface = new ethers.Interface([
      "function executeCall(address dest, uint256 value, bytes calldata data)",
    ]);
    const wrappedCallData = accountIface.encodeFunctionData("executeCall", [
      lobby.target,
      0,
      joinCallData,
    ]);

    // Build userOp
    const userOp = {
      sender: playerWalletAddress,
      nonce: await entryPoint.getNonce(playerWalletAddress, 0),
      initCode: "0x",
      callData: wrappedCallData,
      accountGasLimits: ethers.solidityPacked(
        ["uint128", "uint128"],
        [200000, 150000],
      ),
      preVerificationGas: 50000,
      gasFees: ethers.solidityPacked(
        ["uint128", "uint128"],
        [ethers.parseUnits("5", "gwei"), ethers.parseUnits("10", "gwei")],
      ),
      paymasterAndData: "0x",
      signature: "0x",
    };

    const packed = ethers.AbiCoder.defaultAbiCoder().encode(
      [
        "address",
        "uint256",
        "bytes32",
        "bytes32",
        "bytes32",
        "uint256",
        "bytes32",
        "bytes32",
      ],
      [
        userOp.sender,
        userOp.nonce,
        ethers.keccak256(userOp.initCode),
        ethers.keccak256(userOp.callData),
        userOp.accountGasLimits,
        userOp.preVerificationGas,
        userOp.gasFees,
        ethers.keccak256(userOp.paymasterAndData),
      ],
    );
    const chainId = (await ethers.provider.getNetwork()).chainId;
    const userOpHash = ethers.keccak256(
      ethers.solidityPacked(
        ["bytes32", "address", "uint256"],
        [ethers.keccak256(packed), entryPoint.target, chainId],
      ),
    );

    const pmSig = await paymasterSigner.signMessage(
      ethers.toBeArray(userOpHash),
    );
    userOp.paymasterAndData = ethers.solidityPacked(
      ["address", "bytes"],
      [paymaster.target, pmSig],
    );

    const playerSig = await player.signMessage(ethers.toBeArray(userOpHash));
    userOp.signature = playerSig;

    // Execute via EntryPoint
    await entryPoint.handleOps([userOp], owner.address);

    // Assert
    expect(await lobby.hasJoined(playerWalletAddress)).to.be.true;
  });
});
