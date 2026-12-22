// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

/// @notice TokenFactory'nin oluşturduğu sabit arzlı ERC-20.
/// SimpleToken'dan tek farkı: arz msg.sender'a değil, parametre olarak verilen alıcıya basılır.
/// Sonradan basma (mint) yok.
contract PulseToken is ERC20 {
    /// @param supply_ Tam token cinsinden arz; 18 ondalıkla basılır
    constructor(string memory name_, string memory symbol_, uint256 supply_, address recipient_) ERC20(name_, symbol_) {
        _mint(recipient_, supply_ * 10 ** decimals());
    }
}
