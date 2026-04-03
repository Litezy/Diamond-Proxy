// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "../libraries/LibDiamond.sol";
import "../interfaces/IERC20.sol";
import "../interfaces/IERC721.sol";

contract BorrowerFacet  {
    event LoanCreated(uint256 indexed loanId, address borrower, uint256 tokenId);
    event LoanReturned(uint256 indexed loanId);
    event LoanLiquidated(uint256 indexed loanId);
    
    function borrowNFT(
        uint256 _tokenId,
        uint256 _collateral,
        uint256 _duration
    ) external {
        LibDiamond.DiamondStorage storage ds = LibDiamond.diamondStorage();
        
        // Transfer collateral to diamond
        IERC20(ds.erc20Token).transferFrom(msg.sender, address(this), _collateral);
        
        // Transfer NFT to borrower
        IERC721(ds.erc721Token).transferFrom(address(this), msg.sender, _tokenId);
        
        uint256 loanId = ds.loanCount++;
        LibDiamond.Loan storage loan = ds.loans[loanId];
        
        loan.borrower = msg.sender;
        loan.tokenId = _tokenId;
        loan.collateral = _collateral;
        loan.duration = _duration;
        loan.startTime = block.timestamp;
        loan.active = true;
        
        emit LoanCreated(loanId, msg.sender, _tokenId);
    }

    function returnNFT(uint256 _loanId) external {
        LibDiamond.DiamondStorage storage ds = LibDiamond.diamondStorage();
        LibDiamond.Loan storage loan = ds.loans[_loanId];
        
        require(loan.active, "Loan not active");
        require(msg.sender == loan.borrower, "Not borrower");
        
        // Return NFT to diamond
        IERC721(ds.erc721Token).transferFrom(msg.sender, address(this), loan.tokenId);
        
        // Return collateral to borrower
        IERC20(ds.erc20Token).transfer(loan.borrower, loan.collateral);
        
        loan.active = false;
        
        emit LoanReturned(_loanId);
    }

    function liquidateLoan(uint256 _loanId) external {
        LibDiamond.DiamondStorage storage ds = LibDiamond.diamondStorage();
        LibDiamond.Loan storage loan = ds.loans[_loanId];
        
        require(loan.active, "Loan not active");
        require(block.timestamp >= loan.startTime + loan.duration, "Not expired");
        
        // NFT stays with borrower (they defaulted)
        // Collateral stays with diamond (as penalty)
        loan.active = false;
        
        emit LoanLiquidated(_loanId);
    }

    function getLoan(uint256 _loanId) external view returns (
        address borrower,
        uint256 tokenId,
        uint256 collateral,
        uint256 duration,
        uint256 startTime,
        bool active
    ) {
        LibDiamond.DiamondStorage storage ds = LibDiamond.diamondStorage();
        LibDiamond.Loan storage loan = ds.loans[_loanId];
        
        return (
            loan.borrower,
            loan.tokenId,
            loan.collateral,
            loan.duration,
            loan.startTime,
            loan.active
        );
    }
}