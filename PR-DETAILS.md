## Overview

This PR introduces two core smart contracts that power the Food Forest Collective platform - a decentralized system for managing community food forests on the Stacks blockchain. These contracts enable transparent coordination of permaculture activities, labor tracking, and equitable harvest distribution among community members.

## Contracts Added

### 1. Forest Management Contract (`forest-management.clar`)

**Purpose**: Manages the operational aspects of food forest development and maintenance.

**Key Features**:
- **Planting Zone Registration**: Create and track multiple growing zones with area and description metadata
- **Ecosystem Health Monitoring**: Record biodiversity metrics and environmental indicators per zone
- **Task Management**: Create, assign, and complete maintenance tasks with priority levels
- **Volunteer Coordination**: Register volunteers with skills and track participation
- **Work Party Scheduling**: Organize group maintenance events
- **Resource Allocation**: Track tools, materials, and supplies distributed to zones
- **Zone Lifecycle Management**: Activate and deactivate zones as needed

**Data Structures**:
- 7 comprehensive data maps covering zones, health metrics, tasks, volunteers, work parties, and resources
- 4 counter variables for unique ID generation
- Built-in authorization checks for zone managers and task creators

### 2. Harvest Sharing Contract (`harvest-sharing.clar`)

**Purpose**: Coordinates fair harvest distribution based on labor contributions and community needs.

**Key Features**:
- **Member Registration**: Onboard community members with profile tracking
- **Season Management**: Define growing seasons with date ranges
- **Contribution Tracking**: Record labor hours per member per season with activity descriptions
- **Harvest Scheduling**: Register harvest events with crop type, quantity, and timing
- **Entitlement Calculation**: Automatically calculate fair harvest shares based on contribution ratios
- **Claim Processing**: Enable members to claim their earned harvest portions
- **Surplus Distribution**: Allocate excess harvest to community food programs
- **Lifetime Statistics**: Track member participation and harvest history

**Smart Distribution Logic**:
- Proportional allocation: Member share = (Member hours / Total season hours) × Total harvest
- Anti-double-claim protection
- Season-based contribution isolation

## Technical Highlights

### Clean Clarity Implementation
- ✅ **377 lines** in forest-management.clar
- ✅ **414 lines** in harvest-sharing.clar
- ✅ No cross-contract calls or trait dependencies
- ✅ Proper error handling with descriptive error codes
- ✅ Read-only functions for efficient data queries
- ✅ Validated with `clarinet check` - 0 errors

### Data Integrity
- Unique ID counters prevent collisions
- Status tracking prevents invalid state transitions
- Principal-based authorization for sensitive operations
- Optional types for nullable fields

### Gas Optimization
- Simple map lookups for O(1) reads
- Minimal nested unwraps
- Efficient helper functions for common queries

## Permaculture Alignment

These contracts embody core permaculture ethics:
- **Earth Care**: Ecosystem health monitoring and biodiversity tracking
- **People Care**: Transparent volunteer coordination and community engagement
- **Fair Share**: Mathematical fairness in harvest distribution, surplus to those in need

## Testing

Both contracts successfully compile and pass syntax validation:
```
✔ 2 contracts checked
```

TypeScript test scaffolds generated for comprehensive unit testing.

## Configuration

Updated `Clarinet.toml` with both contract definitions for proper project integration.

## Next Steps

After merge, the platform can:
1. Deploy contracts to devnet/testnet for integration testing
2. Build frontend interfaces for community members
3. Add unit tests for business logic validation
4. Integrate with permaculture education resources
5. Connect to local food system networks

## Impact

This platform enables community food forests to operate with:
- **Transparency**: All contributions and distributions on-chain
- **Fairness**: Mathematical allocation based on actual labor
- **Sustainability**: Long-term tracking of ecosystem health
- **Inclusivity**: Open participation with clear recognition
- **Resilience**: Decentralized coordination without central authority

---

**Contracts validated** ✅  
**Documentation complete** ✅  
**Ready for review** ✅
