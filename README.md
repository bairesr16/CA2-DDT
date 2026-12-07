# CA2-DDT
UrbanMove Taxi Services: Blockchain-based Taxi Booking and Escrow Payment Prototype

Project Title:
Distributed Digital Transactions (CA2) – University: CCT College Dublin – Programme: BSc (Hons) in Computing in IT – Consultant: Robust Blockchain Solutions

---

**Project Introduction**

This document is an introduction and overview of a repository housing a smart contract prototype that has been developed for **UrbanMove Taxi Services**, an Irish Taxi Company interested in investigating and implementing decentralized technologies with the intention to increase transparency, security, and efficiency related to taxi bookings, drivers and payments.

The solution outlines the working of conditional escrow process implemented via Solidity. A passenger deposits fare amount when he books a ride and the deposited fare amount is transferred to the driver if and when a trip is successfully completed. In the event of cancellation of a ride, the money is refunded to the passenger.

---

**Directory Structure**

* `contracts/UrbanMoveTaxiBooking.sol` – Main Solidity smart contract for booking ride, assigning driver to a booked ride, releasing funds based on completion of a ride or cancellation of a ride.
* `README.md` – Summary of all the contents, contract flow and instructions on deployment and testing in local environment.
2. **Driver Acceptance (`acceptBooking`):** Only the selected driver can accept the ride (`Status: Accepted`).  
3. **Trip Completion and Payment Release (`completeAndReleasePayment`):** After completing the journey, the assigned driver executes the payment release action to get the locked-up fare to the driver (`Status: Completed`).  
4. **Cancellation and Refund (`cancelBooking`):** Either passenger or assigned driver can cancel the active ride before its completion to get a refund from escrowed fare (`Status: Cancelled`).  

### Development and Testing  

**Tools and Development Environments**  
- **Smart Contract Languages:** Solidity (^0.8.20)  
- **IDE for Local Testing:** Remix IDE (Remix VM, Injected Provider - MetaMask)  
- **Blockchain Tools:** Ganache, MetaMask, and Python (web3.py)  

**Testing Steps for Remix IDE**  
1. Open `contracts/UrbanMoveTaxiBooking.sol` into Remix IDE.  
2. Use the Soliudty compiler version 0.8.20 for the compile operation.  
3. Launch the deployed contract via **Deploy and Run Transactions** window.  
4. Try the different transitions of status (Created, Accepted, Completed, Cancelled), as well as revert actions such as unauthorized calling, zero fare, and an invalid booking ID.