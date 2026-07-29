// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MinimalAccount {
    address public owner;

    constructor(address _owner) {
        owner = _owner;
    }

    // Renamed to executeCall to avoid selector conflicts
    function executeCall(
        address dest,
        uint256 /* value */,
        bytes calldata data
    ) external {
        (bool success, ) = dest.call(data);
        require(success, "MinimalAccount: call failed");
    }
}

contract MockAccountFactory {
    event AccountCreated(
        address indexed account,
        address indexed owner,
        bytes32 salt
    );

    function createAccount(
        address owner,
        bytes32 salt
    ) external returns (address account) {
        bytes32 saltBytes = keccak256(abi.encodePacked(owner, salt));
        bytes memory bytecode = abi.encodePacked(
            type(MinimalAccount).creationCode,
            abi.encode(owner)
        );
        assembly {
            account := create2(
                0,
                add(bytecode, 0x20),
                mload(bytecode),
                saltBytes
            )
        }
        emit AccountCreated(account, owner, salt);
    }

    function getAddress(
        address owner,
        bytes32 salt
    ) external view returns (address) {
        bytes32 saltBytes = keccak256(abi.encodePacked(owner, salt));
        bytes memory bytecode = abi.encodePacked(
            type(MinimalAccount).creationCode,
            abi.encode(owner)
        );
        bytes32 hash = keccak256(
            abi.encodePacked(
                bytes1(0xff),
                address(this),
                saltBytes,
                keccak256(bytecode)
            )
        );
        return address(uint160(uint256(hash)));
    }
}
