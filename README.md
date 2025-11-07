# Bridge Structural Monitoring

An infrastructure safety platform built on the Stacks blockchain that uses sensor data to monitor bridge conditions, detect structural issues, and schedule maintenance operations.

## Overview

The Bridge Structural Monitoring system provides a decentralized solution for tracking the health and safety of bridge infrastructure. By integrating real-time sensor data with blockchain-based record-keeping, this platform ensures transparent monitoring, early detection of structural anomalies, and coordinated maintenance scheduling.

## Features

### Sensor Monitoring
- **Real-Time Data Collection**: Continuously capture structural sensor readings including stress, vibration, and displacement
- **Multi-Sensor Support**: Monitor various sensor types across bridge structures
- **Threshold Configuration**: Set custom alert thresholds for different sensor measurements
- **Historical Data**: Maintain permanent records of all sensor readings on-chain

### Anomaly Detection
- **Automated Analysis**: Detect structural anomalies based on sensor data patterns
- **Severity Classification**: Categorize issues by risk level (low, medium, high, critical)
- **Alert Generation**: Trigger notifications when thresholds are exceeded
- **Pattern Recognition**: Identify trends that may indicate structural degradation

### Safety Assessment
- **Risk Scoring**: Calculate safety risk scores based on sensor data and inspection results
- **Status Tracking**: Monitor bridge operational status (normal, warning, critical, closed)
- **Inspection Coordination**: Schedule and record professional structural inspections
- **Compliance Verification**: Track adherence to safety standards and regulations

### Maintenance Management
- **Maintenance Scheduling**: Coordinate repair and maintenance operations
- **Work Order Tracking**: Create and manage maintenance tasks
- **Contractor Coordination**: Assign and verify maintenance work completion
- **Resource Planning**: Optimize maintenance schedules based on priority and availability

### Inspection Records
- **Digital Inspection Logs**: Store inspection reports with immutable timestamps
- **Inspector Verification**: Link inspections to certified inspector principals
- **Photo Documentation**: Reference off-chain media associated with inspections
- **Findings Management**: Track identified issues and required remediation

## Smart Contract Architecture

### Core Contract: bridge-monitor

The `bridge-monitor` contract manages all infrastructure monitoring operations including:

- Sensor data recording and validation
- Anomaly detection and alert triggering
- Safety risk assessment
- Inspection scheduling and tracking
- Maintenance work order management
- Administrative controls and reporting

### Key Data Structures

- **Bridges**: Store bridge metadata, location, and status information
- **Sensors**: Track sensor installations, types, and configurations
- **Readings**: Record sensor measurements with timestamps
- **Anomalies**: Document detected structural issues
- **Inspections**: Maintain professional inspection records
- **Maintenance**: Manage work orders and completion status

## Technical Specifications

### Built With
- **Clarity**: Smart contract language for Stacks blockchain
- **Clarinet**: Development and testing framework

### Requirements
- Clarinet v2.0 or higher
- Node.js v16 or higher
- Stacks Blockchain access
- IoT sensor integration capabilities

## Getting Started

### Installation

```bash
# Clone the repository
git clone https://github.com/davidscott34805/Bridge-structural-monitoring.git

# Navigate to project directory
cd Bridge-structural-monitoring

# Install dependencies
npm install

# Verify contract syntax
clarinet check
```

### Running Tests

```bash
# Run all tests
npm test

# Run specific test suite
clarinet test tests/bridge-monitor_test.ts
```

### Deployment

```bash
# Deploy to testnet
clarinet deploy --testnet

# Deploy to mainnet (requires configuration)
clarinet deploy --mainnet
```

## Usage Examples

### Registering a Bridge

```clarity
(contract-call? .bridge-monitor register-bridge
  "Golden Gate Bridge"
  "San Francisco, CA"
  "suspension"
  u100)
```

### Recording Sensor Data

```clarity
(contract-call? .bridge-monitor record-sensor-reading
  u1    ;; sensor-id
  u450  ;; reading-value
  "kPa") ;; unit
```

### Detecting Anomalies

```clarity
(contract-call? .bridge-monitor report-anomaly
  u1       ;; bridge-id
  "stress" ;; anomaly-type
  "high"   ;; severity
  "Stress levels exceeding design limits")
```

### Scheduling Maintenance

```clarity
(contract-call? .bridge-monitor schedule-maintenance
  u1      ;; bridge-id
  "structural repair"
  u500000 ;; scheduled-height
  tx-sender) ;; assigned-contractor
```

## Security Considerations

- **Access Control**: Only authorized inspectors and administrators can submit official data
- **Data Validation**: Sensor readings validated against acceptable ranges
- **Inspector Verification**: Inspections linked to certified professional principals
- **Immutable Records**: All sensor data and inspection reports permanently stored

## Use Cases

- **Highway Bridge Monitoring**: State DOT infrastructure safety programs
- **Railroad Bridge Safety**: Rail company structural monitoring systems
- **Urban Infrastructure**: Municipal bridge maintenance coordination
- **Historic Structure Preservation**: Monitoring aging bridges requiring special care
- **Private Bridge Management**: Commercial and private bridge operator systems

## Monitoring Capabilities

### Structural Parameters
- Stress and strain measurements
- Vibration analysis
- Displacement tracking
- Load distribution
- Temperature effects
- Corrosion detection

### Alert Types
- Threshold exceedance warnings
- Rapid structural changes
- Accumulated degradation alerts
- Inspection due notifications
- Maintenance scheduling reminders

## Roadmap

- [ ] Integration with IoT sensor networks
- [ ] Machine learning anomaly detection models
- [ ] Mobile inspection applications
- [ ] Public safety dashboards
- [ ] Integration with weather services
- [ ] Predictive maintenance algorithms
- [ ] Multi-bridge network analysis

## Contributing

We welcome contributions! Please see our contributing guidelines for details on:

- Code style and standards
- Pull request process
- Testing requirements
- Documentation expectations

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For questions, issues, or feature requests:
- Open an issue on GitHub
- Contact the development team
- Join our infrastructure safety community

## Acknowledgments

Built to enhance public safety through blockchain transparency. Special thanks to structural engineers and infrastructure professionals who provide guidance on monitoring requirements.

---

**Status**: Active Development  
**Version**: 1.0.0  
**Last Updated**: 2025
