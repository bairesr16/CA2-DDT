// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract UrbanMoveTaxiBooking {
    enum BookingStatus {
        Created,
        Accepted,
        Completed,
        Cancelled
    }

    struct DriverProfile {
    bool isVerified;
    string spsvLicenseId;
}

    struct Booking {
        uint256 id;
        address payable passenger;
        address payable driver;
        uint256 fare;
        BookingStatus status;
    }


    uint256 public bookingCounter;
    mapping(uint256 => Booking) public bookings;
    address public operator;
    mapping(address => DriverProfile) public verifiedDrivers;

    event BookingCreated(
        uint256 indexed bookingId,
        address indexed passenger,
        address indexed driver,
        uint256 fare
    );
    event BookingAccepted(uint256 indexed bookingId, address indexed driver);
    event TripCompletedAndPaid(
        uint256 indexed bookingId,
        address indexed driver,
        uint256 amount
    );
    event BookingCancelled(
        uint256 indexed bookingId,
        address indexed passenger,
        uint256 refundedAmount
    );

    event DriverVerified(address indexed driver, string spsvLicenseId);
    event DriverRevoked(address indexed driver);

    modifier bookingExists(uint256 _bookingId) {
        require(_bookingId > 0 && _bookingId <= bookingCounter, "Booking does not exist");
        _;
    }

    modifier onlyPassenger(uint256 _bookingId) {
        require(msg.sender == bookings[_bookingId].passenger, "Only passenger allowed");
        _;
    }

    modifier onlyDriver(uint256 _bookingId) {
        require(msg.sender == bookings[_bookingId].driver, "Only assigned driver allowed");
        _;
    }

    modifier onlyOperator() {
        require(msg.sender == operator, "Only UrbanMove operator allowed");
        _;
    }

    constructor() {
        operator = msg.sender;
    }

    function registerVerifiedDriver(address _driver, string calldata _spsvLicenseId)
        external
        onlyOperator
    {
        require(_driver != address(0), "Invalid driver address");
        require(bytes(_spsvLicenseId).length > 0, "License ID required");

        verifiedDrivers[_driver] = DriverProfile({
            isVerified: true,
            spsvLicenseId: _spsvLicenseId
        });

        emit DriverVerified(_driver, _spsvLicenseId);
    }

    function revokeDriver(address _driver) external onlyOperator {
        require(verifiedDrivers[_driver].isVerified, "Driver is not verified");
        verifiedDrivers[_driver].isVerified = false;
        emit DriverRevoked(_driver);
    }

    function createBooking(address payable _driver) external payable returns (uint256) {
        require(_driver != address(0), "Invalid driver address");
        require(verifiedDrivers[_driver].isVerified, "Driver is not verified by UrbanMove");
        require(_driver != msg.sender, "Passenger and driver cannot be the same");
        require(msg.value > 0, "Fare must be greater than zero");

        bookingCounter += 1;
        uint256 newId = bookingCounter;

        bookings[newId] = Booking({
            id: newId,
            passenger: payable(msg.sender),
            driver: _driver,
            fare: msg.value,
            status: BookingStatus.Created
        });

        emit BookingCreated(newId, msg.sender, _driver, msg.value);
        return newId;
    }

    function acceptBooking(uint256 _bookingId)
        external
        bookingExists(_bookingId)
        onlyDriver(_bookingId)
    {
        Booking storage b = bookings[_bookingId];
        require(b.status == BookingStatus.Created, "Booking not in Created state");
        require(verifiedDrivers[msg.sender].isVerified, "Driver verification revoked");
        b.status = BookingStatus.Accepted;
        emit BookingAccepted(_bookingId, msg.sender);
    }

    function completeAndReleasePayment(uint256 _bookingId)
        external
        bookingExists(_bookingId)
        onlyDriver(_bookingId)
    {
        Booking storage b = bookings[_bookingId];
        require(b.status == BookingStatus.Accepted, "Booking must be Accepted first");

        uint256 payout = b.fare;
        b.status = BookingStatus.Completed;
        b.fare = 0;

        emit TripCompletedAndPaid(_bookingId, b.driver, payout);

        (bool sent, ) = b.driver.call{value: payout}("");
        require(sent, "Failed to send fare to driver");
    }

    function cancelBooking(uint256 _bookingId)
        external
        bookingExists(_bookingId)
    {
        Booking storage b = bookings[_bookingId];
        require(
            msg.sender == b.passenger || msg.sender == b.driver,
            "Only passenger or driver can cancel"
        );
        require(
            b.status == BookingStatus.Created || b.status == BookingStatus.Accepted,
            "Cannot cancel completed or already cancelled booking"
        );

        uint256 refund = b.fare;
        b.status = BookingStatus.Cancelled;
        b.fare = 0;

        emit BookingCancelled(_bookingId, b.passenger, refund);

        if (refund > 0) {
            (bool sent, ) = b.passenger.call{value: refund}("");
            require(sent, "Failed to refund passenger");
        }
    }

    function getBooking(uint256 _bookingId)
        external
        view
        bookingExists(_bookingId)
        returns (
            uint256 id,
            address passenger,
            address driver,
            uint256 fare,
            BookingStatus status
        )
    {
        Booking storage b = bookings[_bookingId];
        return (b.id, b.passenger, b.driver, b.fare, b.status);
    }
}