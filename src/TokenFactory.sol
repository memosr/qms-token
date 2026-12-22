// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {PulseToken} from "./PulseToken.sol";

/// @notice QMS Pulse'ın Deploy sekmesinin kullandığı factory.
/// Her çağrı yeni bir PulseToken oluşturur ve tüm arzı çağıran kişiye basar.
/// Owner, ücret veya yükseltme yok; kontrat para tutmaz (payable fonksiyonu yok).
contract TokenFactory {
    /// @param supply Tam token cinsinden arz (token'da 18 ondalıkla basılır)
    event TokenCreated(address indexed creator, address indexed token, string name, string symbol, uint256 supply);

    /// @notice Oluşturulan toplam token sayısı
    uint256 public totalTokens;

    /// @notice En az bir token oluşturmuş farklı adres sayısı
    uint256 public uniqueCreators;

    /// @notice Her adresin oluşturduğu token sayısı
    mapping(address creator => uint256 count) public tokensCreatedBy;

    function createToken(string calldata name, string calldata symbol, uint256 supply)
        external
        returns (address token)
    {
        if (tokensCreatedBy[msg.sender] == 0) uniqueCreators++;
        tokensCreatedBy[msg.sender]++;
        totalTokens++;

        token = address(new PulseToken(name, symbol, supply, msg.sender));
        // Token adresi ancak oluşturulduktan sonra bilinir; PulseToken'ın constructor'ı dışarı çağrı yapmaz
        // forge-lint: disable-next-line(reentrancy-events)
        emit TokenCreated(msg.sender, token, name, symbol, supply);
    }
}
