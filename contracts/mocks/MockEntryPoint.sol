// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@account-abstraction/contracts/interfaces/IEntryPoint.sol";
import "@account-abstraction/contracts/interfaces/PackedUserOperation.sol";

contract MockEntryPoint is IEntryPoint {
    mapping(address => mapping(uint256 => uint256)) public nonce;

    function getNonce(
        address sender,
        uint192 key
    ) external view override returns (uint256) {
        return nonce[sender][key];
    }

    function incrementNonce(uint192 key) external override {}

    function handleOps(
        PackedUserOperation[] calldata ops,
        address payable /* beneficiary */
    ) external override {
        for (uint256 i = 0; i < ops.length; i++) {
            (bool success, bytes memory returndata) = ops[i].sender.call(
                ops[i].callData
            );
            if (!success) {
                // Decode the revert reason if possible
                if (returndata.length > 0) {
                    // Bubble up the inner revert reason
                    assembly {
                        revert(add(returndata, 0x20), mload(returndata))
                    }
                }
                revert("FailedOp");
            }
            nonce[ops[i].sender][0]++;
        }
    }

    function getSenderAddress(bytes calldata) external pure override {
        revert SenderAddressResult(address(0));
    }

    function handleAggregatedOps(
        UserOpsPerAggregator[] calldata,
        address payable
    ) external override {}

    function getUserOpHash(
        PackedUserOperation calldata userOp
    ) external pure override returns (bytes32) {
        return keccak256(abi.encode(userOp));
    }

    function balanceOf(address) external pure override returns (uint256) {
        return 0;
    }

    function depositTo(address) external payable override {}

    function addStake(uint32) external payable override {}

    function unlockStake() external override {}

    function withdrawStake(address payable) external override {}

    function withdrawTo(address payable, uint256) external override {}

    function getDepositInfo(
        address
    ) external pure override returns (IStakeManager.DepositInfo memory info) {
        return info;
    }

    function delegateAndRevert(address, bytes calldata) external pure override {
        revert("not implemented");
    }

    fallback() external {
        if (bytes4(msg.data) == 0x01ffc9a7) {
            bytes memory ret = abi.encode(true);
            assembly {
                return(add(ret, 0x20), mload(ret))
            }
        }
        revert("MockEntryPoint: function not found");
    }
}
