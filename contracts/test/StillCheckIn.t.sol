// SPDX-License-Identifier: AGPL-3.0-only
pragma solidity 0.8.24;

import {Test} from "forge-std/Test.sol";
import {StillCheckIn} from "../src/StillCheckIn.sol";

/// @dev A smart wallet as Base Account is one: a contract that makes the call itself.
contract SmartWallet {
    function call(address target, bytes calldata data) external returns (bool ok, bytes memory out) {
        (ok, out) = target.call(data);
    }
}

contract StillCheckInTest is Test {
    event CheckedIn(address indexed wallet, uint32 indexed day, uint32 streak);

    StillCheckIn internal checkIn;
    address internal alice = address(0xA11CE);
    address internal bob = address(0xB0B);
    // 2026-12-05 00:00:00 UTC: the season's first day.
    uint256 internal constant SEASON_START = 1796428800;
    uint32 internal constant FIRST_DAY = uint32(SEASON_START / 1 days);
    // Stills' Builder Code as ERC-8021 appends it: the code, its length, schema 0, then the marker.
    bytes internal constant SUFFIX = hex"62635f7a3275756f3464740b0080218021802180218021802180218021";

    // Time is kept here, never read back from block.timestamp: via_ir keeps the test's own reading after vm.warp.
    uint256 internal at;

    function setUp() public {
        checkIn = new StillCheckIn();
        at = SEASON_START + 9 hours;
        vm.warp(at);
    }

    function nextDays(uint256 n) internal {
        at += n * 1 days;
        vm.warp(at);
    }

    function test_firstCheckInIsDayOneOfAStreak() public {
        vm.expectEmit(true, true, false, true, address(checkIn));
        emit CheckedIn(alice, FIRST_DAY, 1);
        vm.prank(alice);
        assertEq(checkIn.checkIn(), 1);
        (uint32 day, uint32 streak) = checkIn.lastOf(alice);
        assertEq(day, FIRST_DAY);
        assertEq(streak, 1);
        assertEq(checkIn.streakOf(alice), 1);
    }

    function test_onceAUtcDay() public {
        vm.startPrank(alice);
        checkIn.checkIn();
        vm.warp(SEASON_START + 1 days - 1); // 23:59:59 the same day (absolute times here)
        vm.expectRevert(abi.encodeWithSelector(StillCheckIn.AlreadyCheckedIn.selector, FIRST_DAY));
        checkIn.checkIn();
        vm.warp(SEASON_START + 1 days); // 00:00:00 the next
        assertEq(checkIn.checkIn(), 2);
        vm.stopPrank();
    }

    function test_aMissedDayStartsAgain() public {
        vm.startPrank(alice);
        checkIn.checkIn();
        nextDays(1);
        assertEq(checkIn.checkIn(), 2);
        nextDays(1);
        assertEq(checkIn.checkIn(), 3);
        nextDays(2); // a day missed
        assertEq(checkIn.checkIn(), 1);
        vm.stopPrank();
    }

    function test_thirtyDaysInARow() public {
        vm.startPrank(alice);
        for (uint32 i = 1; i <= 30; i++) {
            assertEq(checkIn.checkIn(), i);
            nextDays(1);
        }
        vm.stopPrank();
    }

    function test_streakOfFadesAfterAMissedDay() public {
        assertEq(checkIn.streakOf(alice), 0);
        vm.prank(alice);
        checkIn.checkIn();
        nextDays(1);
        assertEq(checkIn.streakOf(alice), 1, "yesterday's streak still stands today");
        nextDays(1);
        assertEq(checkIn.streakOf(alice), 0, "two days on, it is gone");
    }

    function test_walletsAreTheirOwn() public {
        vm.prank(alice);
        checkIn.checkIn();
        vm.prank(bob);
        assertEq(checkIn.checkIn(), 1);
        nextDays(1);
        vm.prank(bob);
        assertEq(checkIn.checkIn(), 2);
        assertEq(checkIn.streakOf(alice), 1);
    }

    function test_aBuilderCodeAfterTheSelectorIsIgnored() public {
        vm.prank(alice);
        (bool ok, bytes memory out) = address(checkIn).call(abi.encodePacked(StillCheckIn.checkIn.selector, SUFFIX));
        assertTrue(ok);
        assertEq(abi.decode(out, (uint32)), 1);
    }

    function test_aSmartWalletChecksItselfIn() public {
        SmartWallet wallet = new SmartWallet();
        vm.expectEmit(true, true, false, true, address(checkIn));
        emit CheckedIn(address(wallet), FIRST_DAY, 1);
        (bool ok,) = wallet.call(address(checkIn), abi.encodePacked(StillCheckIn.checkIn.selector, SUFFIX));
        assertTrue(ok);
        (, uint32 streak) = checkIn.lastOf(address(wallet));
        assertEq(streak, 1);
    }

    function test_takesNoEth() public {
        vm.deal(alice, 1 ether);
        vm.prank(alice);
        (bool ok,) = address(checkIn).call{value: 1 wei}(abi.encodeWithSelector(StillCheckIn.checkIn.selector));
        assertFalse(ok);
        (bool sent,) = address(checkIn).call{value: 1 wei}("");
        assertFalse(sent);
        assertEq(address(checkIn).balance, 0);
    }

    function testFuzz_aDayIsTheUtcDay(uint256 when) public {
        when = bound(when, SEASON_START, SEASON_START + 3650 days);
        vm.warp(when);
        vm.prank(alice);
        checkIn.checkIn();
        (uint32 day,) = checkIn.lastOf(alice);
        assertEq(day, uint32(when / 86400));
    }
}
