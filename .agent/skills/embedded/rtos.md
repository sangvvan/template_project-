# Skill: embedded/rtos

## Status
Placeholder — fill in when your department standardizes on an RTOS.

## Sections to define
- Task naming and priority conventions
- Queue/semaphore/mutex usage patterns
- Stack size guidelines per task type
- ISR-safe vs task-context function rules
- Watchdog timer conventions
- Power management patterns

## LLM routing for RTOS tasks
```
target: cloud  → all RTOS design tasks
                 Reason: timing, priority inversion, deadlock risks
                 require careful reasoning — not suitable for local LLM
```

## Reference
When filling this out, consult:
- FreeRTOS best practices: https://www.freertos.org/Documentation
- Zephyr RTOS docs: https://docs.zephyrproject.org
