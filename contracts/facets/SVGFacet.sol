// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "../libraries/LibDiamond.sol";

contract SVGFacet {
    event NFTMetadataSet(uint256 indexed tokenId, string name, string description);

    function setNFTMetadata(
        uint256 _tokenId,
        string calldata _name,
        string calldata _description
    ) external {
        LibDiamond.DiamondStorage storage ds = LibDiamond.diamondStorage();
        require(msg.sender == ds.owner, "Not owner");
        
        ds.nftNames[_tokenId] = _name;
        ds.nftDescriptions[_tokenId] = _description;
        
        emit NFTMetadataSet(_tokenId, _name, _description);
    }

    // ✅ Changed from 'external' to 'public' so it can be called internally
    function generateSVG(uint256 _tokenId) public view returns (string memory) {
        LibDiamond.DiamondStorage storage ds = LibDiamond.diamondStorage();
        
        string memory name = ds.nftNames[_tokenId];
        if (bytes(name).length == 0) {
            name = "Diamond NFT";
        }
        
        return string(abi.encodePacked(
            '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 400 400">',
            '<rect width="400" height="400" fill="#0d0d0d"/>',
            '<circle cx="200" cy="200" r="120" fill="#ff2d78" opacity="0.2"/>',
            '<circle cx="200" cy="200" r="80" fill="#ff2d78" opacity="0.4"/>',
            '<circle cx="200" cy="200" r="40" fill="#ff2d78" opacity="0.6"/>',
            '<text x="200" y="180" text-anchor="middle" fill="#f5f5f5" ',
            'font-family="monospace" font-size="20">', name, '</text>',
            '<text x="200" y="220" text-anchor="middle" fill="#888" ',
            'font-family="monospace" font-size="12">ID: ', uint2str(_tokenId), '</text>',
            '</svg>'
        ));
    }

    function tokenURI(uint256 _tokenId) external view returns (string memory) {
        LibDiamond.DiamondStorage storage ds = LibDiamond.diamondStorage();
        
        // ✅ Now this internal call works because generateSVG is 'public'
        string memory svg = generateSVG(_tokenId);
        string memory name = ds.nftNames[_tokenId];
        string memory description = ds.nftDescriptions[_tokenId];
        
        string memory json = string(abi.encodePacked(
            '{"name":"', name, '",',
            '"description":"', description, '",',
            '"image":"data:image/svg+xml;base64,', base64Encode(bytes(svg)), '"}'
        ));
        
        return string(abi.encodePacked("data:application/json;base64,", base64Encode(bytes(json))));
    }

    function uint2str(uint256 _i) internal pure returns (string memory) {
        if (_i == 0) return "0";
        uint256 j = _i;
        uint256 len;
        while (j != 0) { len++; j /= 10; }
        bytes memory bstr = new bytes(len);
        uint256 k = len;
        while (_i != 0) { k = k - 1; uint8 temp = (48 + uint8(_i - _i / 10 * 10)); bytes1 b1 = bytes1(temp); bstr[k] = b1; _i /= 10; }
        return string(bstr);
    }

    function base64Encode(bytes memory _data) internal pure returns (string memory) {
        // Simplified - use base64-solidity library in production
        return "BASE64_PLACEHOLDER";
    }
}