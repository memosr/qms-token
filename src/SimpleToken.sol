// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @notice QMS Pulse ile oluşturulan basit ERC-20.
/// Tüm arz, deploy eden kişiye basılır. Sonradan basma (mint) yok.
contract SimpleToken is ERC20 {
    constructor(string memory name_, string memory symbol_, uint256 supply_)
        ERC20(name_, symbol_)
    {
        _mint(msg.sender, supply_ * 10 ** decimals());
    }
}
