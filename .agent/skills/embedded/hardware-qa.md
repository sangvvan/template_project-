# Skill: embedded/hardware-qa

## Status
Placeholder — fill in when your department defines hardware QA protocols.

## Sections to define
- Test rig setup and connection procedures
- Firmware flashing commands (openocd, pyocd, esptool...)
- Hardware-in-the-loop (HIL) test patterns
- Signal verification (oscilloscope, logic analyzer checkpoints)
- Power consumption test thresholds
- Temperature/stress test procedures
- Pass/fail criteria for each module type

## QA Agent behavior for embedded
When this skill is loaded, QA Agent should:
1. Generate unit tests for pure logic (can run on host)
2. Generate integration test plans for hardware-dependent code
3. Flag tests that require physical hardware with tag: [HIL]
4. Never mark a hardware task as fully QA-passed without HIL confirmation

## TODO
- Add your flashing toolchain commands
- Add signal test checkpoints per module
- Add CI/CD integration with hardware test rig
