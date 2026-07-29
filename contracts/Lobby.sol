// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Lobby {
    address[] public players;
    mapping(address => bool) public hasJoined;

    event PlayerJoined(address indexed player);

    function join() external {
        require(!hasJoined[msg.sender], "Already joined");
        hasJoined[msg.sender] = true;
        players.push(msg.sender);
        emit PlayerJoined(msg.sender);
    }

    function playerCount() external view returns (uint256) {
        return players.length;
    }
}
