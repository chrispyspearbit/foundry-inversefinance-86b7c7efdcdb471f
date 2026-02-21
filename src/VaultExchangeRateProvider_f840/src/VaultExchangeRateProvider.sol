// SPDX-License-Identifier: MIT
pragma solidity ^0.8.21;

interface IERC4626 {
    function totalAssets() external view returns(uint);
    function totalSupply() external view returns(uint);
}

interface IFeed {
    function latestAnswer() external view returns(int256);
}

contract VaultExchangeRateProvider{
    IERC4626 public vault;
    IFeed public assetFeed;
    address public owner;

    constructor(address _vault, address _assetFeed, address _owner) {
        vault = IERC4626(_vault);
        assetFeed = IFeed(_assetFeed);
        owner = _owner;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only Owner");
        _;
    }

    function exchangeRate() public view returns(uint){
        return vault.totalAssets() * 1e18 / vault.totalSupply();
    }

    function lastUpdate() external view returns(uint){
        return block.timestamp;
    }
    
    function latestAnswer() external view returns(uint){
        return uint(assetFeed.latestAnswer()) * exchangeRate() / 1e18;
    }

    /// Admin

    function setFeed(address _assetFeed) external onlyOwner {
        assetFeed = IFeed(_assetFeed);
    }

    function transferOwnership(address _owner) external onlyOwner {
        owner = _owner;
    }
}
