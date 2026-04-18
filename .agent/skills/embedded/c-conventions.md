# Skill: embedded/c-conventions

## Purpose
Conventions for firmware and embedded systems code in your department's tools.
Extend this file as your team establishes more standards.

## Language standard
C99 or C11 — specify in project CMakeLists.txt or Makefile

## Naming conventions
```c
// Types — PascalCase with _t suffix
typedef struct { ... } MotorDriver_t;
typedef enum  { ... } SystemState_t;

// Functions — ModuleName_ActionDescription
void MotorDriver_Init(MotorDriver_t* driver);
bool MotorDriver_SetSpeed(MotorDriver_t* driver, uint16_t rpm);

// Constants and macros — SCREAMING_SNAKE_CASE
#define MAX_MOTOR_RPM     4000U
#define UART_BUFFER_SIZE  256U

// Variables — camelCase for local, g_ prefix for globals
uint8_t rxBuffer[UART_BUFFER_SIZE];
static volatile bool g_TimerExpired = false;

// Pointers — p prefix
MotorDriver_t* pDriver;
```

## Safety rules (MISRA-inspired)
```c
// Always check return values
bool ok = MotorDriver_SetSpeed(pDriver, 1000U);
if (!ok) { /* handle error */ }

// No dynamic memory allocation in firmware
// malloc/free → FORBIDDEN in embedded context

// No recursion — stack depth must be deterministic

// All variables initialized at declaration
uint16_t speed = 0U;    // correct
uint16_t speed;         // WRONG — undefined value

// Unsigned literals for unsigned types
uint32_t timeout = 5000U;   // correct
uint32_t timeout = 5000;    // WRONG — signed literal

// No implicit type conversions
uint8_t  small = (uint8_t)(largeValue & 0xFFU);  // explicit cast
```

## Header file pattern
```c
// motor_driver.h
#ifndef MOTOR_DRIVER_H
#define MOTOR_DRIVER_H

#include <stdint.h>
#include <stdbool.h>

typedef struct {
    uint16_t max_rpm;
    uint8_t  pwm_channel;
    bool     is_initialized;
} MotorDriver_t;

bool MotorDriver_Init(MotorDriver_t* pDriver, uint8_t pwm_channel);
bool MotorDriver_SetSpeed(MotorDriver_t* pDriver, uint16_t rpm);
void MotorDriver_Stop(MotorDriver_t* pDriver);

#endif /* MOTOR_DRIVER_H */
```

## LLM routing for embedded tasks
```
target: local  → struct definitions, header files, unit test stubs,
                 simple driver init functions, CMakeLists entries
target: cloud  → interrupt handlers, DMA config, RTOS task design,
                 timing-critical code, hardware abstraction layers,
                 any code touching registers directly
```

## TODO — add your department's specifics here
- Target MCU families (STM32, ESP32, RP2040...)
- RTOS in use (FreeRTOS, Zephyr, bare-metal...)
- HAL conventions
- Flash/debug toolchain
- CI hardware-in-the-loop test setup
