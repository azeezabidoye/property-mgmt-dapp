// SPDX-License-Identifier: MIT
pragma solidity ^0.8.3;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {IERC20} from "@openzeppelin/contracts/interfaces/IERC20.sol";

error NOT_OWNER();

contract PropertyMgmt is ERC20 {
    address public owner; // sets owner
    address tokenAddress; //  Reps deployed ERC20 contract address
    uint256 totalPropertyFund; // Total Money from sales of properties

    constructor(uint256 initialSupply) ERC20("W3BCXIV", "CXIV") {
        _mint(msg.sender, initialSupply);
    }

    modifier notOwner() {
        if (msg.sender != owner) {
            revert NOT_OWNER();
        }
        _;
    }
    event BuyProperty(
        address indexed buyer,
        uint256 propertyIndex,
        uint256 indexed propertyPrice
    );

    struct Property {
        string propertyName;
        uint256 propertyPrice;
        bool isSold;
    }

    Property[] public properties;
    mapping(address => string) public propertyList;

    mapping(address => uint) public balances;

    function createProperty(
        string memory _propertyName,
        uint256 _propertyPrice
    ) external {
        Property memory property = Property({
            propertyName: _propertyName,
            propertyPrice: _propertyPrice,
            isSold: false
        });
        properties.push(property);
    }

    function getProperties() external view returns (Property[] memory) {
        return (properties);
    }

    function buyProperty(
        address _buyer,
        uint256 _propertyIndex,
        uint256 _amount
    ) external {
        require(
            properties[_propertyIndex].isSold == false,
            "Property already sold"
        );
        require(_buyer != address(0), "Invalid address");
        require(
            balances[_buyer] >= properties[_propertyIndex].propertyPrice,
            "Insufficient balance"
        );

        _amount = properties[_propertyIndex].propertyPrice;
        totalPropertyFund = totalPropertyFund + _amount;

        bool buyNewProperty = IERC20(tokenAddress).transferFrom(
            _buyer,
            address(this),
            _amount
        );
        require(buyNewProperty, "Payment Failed!");

        properties[_propertyIndex].isSold = true;

        // emit BuyProperty(_buyer, _propertyIndex, properties[propertyPrice]);
    }

    // function deleteProperty(uint256 _propertyIndex) external onlyOwner {

    // }
}
