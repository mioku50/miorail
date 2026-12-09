// SPDX-License-Identifier: AGPL-3.0-only
pragma solidity 0.8.24;

/// @title Still Check-In
/// @notice A wallet's daily check-in on Stills (miorail.xyz): once a UTC day, sent by the wallet itself, with the days in
/// a row it has checked in kept here. Stills reads the event to count a day of its season; anyone can read the same.
/// @dev Nothing is paid, held or owned: no owner, no admin, no funds, no upgrade. A day is block.timestamp / 1 days, the
/// UTC day. Calldata after the selector, such as a Builder Code (ERC-8021), is ignored.
contract StillCheckIn {
    /// @notice A check-in: the wallet, its UTC day (days since 1970-01-01), and its days in a row, this one included.
    event CheckedIn(address indexed wallet, uint32 indexed day, uint32 streak);

    error AlreadyCheckedIn(uint32 day);

    struct Last {
        uint32 day;
        uint32 streak;
    }

    /// @notice A wallet's last check-in: its UTC day and the streak it made; both 0 before the first.
    mapping(address => Last) public lastOf;

    /// @notice Checks the calling wallet in for today. A second check-in the same UTC day reverts.
    /// @return streak The wallet's days in a row, today's included.
    function checkIn() external returns (uint32 streak) {
        uint32 day = uint32(block.timestamp / 1 days);
        Last memory last = lastOf[msg.sender];
        if (last.streak != 0 && last.day == day) revert AlreadyCheckedIn(day);
        streak = last.streak != 0 && last.day + 1 == day ? last.streak + 1 : 1;
        lastOf[msg.sender] = Last(day, streak);
        emit CheckedIn(msg.sender, day, streak);
    }

    /// @notice A wallet's streak as it stands now: its last one while it checked in today or yesterday, else 0.
    function streakOf(address wallet) external view returns (uint32) {
        Last memory last = lastOf[wallet];
        uint32 day = uint32(block.timestamp / 1 days);
        return last.streak != 0 && (last.day == day || last.day + 1 == day) ? last.streak : 0;
    }
}
