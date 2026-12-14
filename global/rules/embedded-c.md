---
paths:
  - "**/*.c"
  - "**/*.h"
  - "**/prj.conf"
  - "**/Kconfig*"
  - "**/*.overlay"
  - "**/*.dts"
  - "**/*.dtsi"
  - "**/west.yml"
  - "**/tests/project.yml"
---
# Embedded C (Zephyr 4.2.0-rc3 fork, FreeRTOS 10.2.1, GCC 10.3 arm-none-eabi, Ceedling 1.0.0)

- Trap: `k_work_submit()` and `k_sem_give()` are the ISR-safe Zephyr calls. `k_mutex_lock()` and
  `k_mutex_unlock()` are thread-only, so never call them from an interrupt.
- Don't block in an ISR. Pass `K_NO_WAIT` to `k_sem_take()`, `k_queue_get()` and other timeout APIs when
  called from interrupt context.
- Do keep a `k_timer` expiry handler to one `k_work_submit()`: it runs in the system clock interrupt.
- Do move slow work out of an ISR into a work item or thread. A blocking work handler stalls every item
  queued behind it.
- Don't call any kernel API from a zero-latency interrupt. Zephyr treats that as undefined behavior.
- Don't use `k_busy_wait()` for long delays in threads. Use `k_sleep()` or `k_msleep()`, which yield the CPU.
- Trap: a low-power state can stop the system timer, so `k_busy_wait()` in a device resume callback can
  misbehave.
- Trap: after a sleep, `k_work_schedule()` timers may fire late. Keep an RTC deadline to detect overdue
  work.
- Do get devices from devicetree with `DEVICE_DT_GET()` or `GPIO_DT_SPEC_GET(DT_ALIAS(x), gpios)`, never
  hard-coded controller or pin numbers.
- Do check `device_is_ready()` (or `gpio_is_ready_dt()` for GPIO specs) before first use. A pointer from
  `DEVICE_DT_GET()` is not checked for readiness.
- Do test Kconfig symbols with `IS_ENABLED(CONFIG_X)` in C `if` statements. Use `#if defined(CONFIG_X)` in
  preprocessor lines, since `IS_ENABLED` inside `#if` is discouraged.
- Don't `#define CONFIG_X` in source. Set it in `prj.conf`, a board defconfig or the build, where Kconfig
  assignments live.
- Do register every module with `LOG_MODULE_REGISTER(name, LEVEL)` before using `LOG_*` macros.
- Trap: `CONFIG_LOG_OVERRIDE_LEVEL` raises any module whose level is unset or lower than the override, so a
  global debug override floods every module.
- Do pin every `west.yml` project `revision` to a tag or full SHA. A missing revision means `master`.
- Do use sysbuild (`west build --sysbuild`) when an app ships with MCUboot or another image, instead of
  merging images by hand.
- Trap: NVS writes data first and metadata second. A power cut between the two loses that write. Use
  sector sizes that are a power of two and a multiple of the erase page, with at least 2 sectors.
- Don't call non-`FromISR` FreeRTOS APIs (`xSemaphoreGive()`, `xQueueSend()`) from an ISR. Use the
  `...FromISR()` variant (semphr.h:394).
- Do pass `pxHigherPriorityTaskWoken` to `xSemaphoreGiveFromISR()`, then call `portYIELD_FROM_ISR()` on
  ISR exit when it is `pdTRUE` (semphr.h:538-560, portmacro.h:93).
- Do use `xSemaphoreCreateMutex()` for a lock shared by tasks. Binary semaphores have no priority
  inheritance (semphr.h:65-69).
- Trap: `configASSERT()` is an empty macro unless `FreeRTOSConfig.h` defines it (FreeRTOS.h:240-241).
  Define it so failures halt.
- Do set `configCHECK_FOR_STACK_OVERFLOW` and implement `vApplicationStackOverflowHook()` (tasks.c:402-404).
- Trap: `uxTaskGetStackHighWaterMark()` needs `INCLUDE_uxTaskGetStackHighWaterMark 1`
  (FreeRTOSConfig.h:107). Without it the stack fill pattern is off (tasks.c:86).
- Don't call `malloc()` from an ISR; heap locks are not ISR-safe.
- Do mark variables shared between an ISR and main `volatile`.
  Trap: `volatile` gives no atomicity and no ordering against non-volatile accesses (GCC Volatiles).
- Trap: a 64-bit variable shared with an ISR is not read in one access on a 32-bit core. Guard reads of
  `RXtimeOutTick` (usart.c:30, read in main at :43 and in the ISR at :67) with a critical section.
- Do save and restore PRIMASK around a critical section, not an unconditional `__enable_irq()`. The
  repo CMSIS header provides the pair at cmsis_gcc.h:199-213.
- Trap: type-punning through a pointer cast is undefined even when the cast is to a union. Use a union or
  `memcpy()`. Strict aliasing is on at -O2, -Os (GCC Optimize Options).
- Trap: signed overflow is undefined unless `-fwrapv`, which GCC documents as making signed add, subtract
  and multiply wrap. Use unsigned types for counters and timestamps that wrap.
- Don't use unbounded `sprintf()`, `strcpy()` or `strcat()` on fixed buffers. GCC flags these with
  `-Wformat-overflow` and `-Wstringop-overflow`.
- Do build with `-Wall -Wstrict-prototypes -Werror` and write no-argument functions as `f(void)`.
- Do check `CMAKE_C_STANDARD` before using C11 features; firmware projects often pin C99.
- Do mark wire-format structs `__attribute__((packed))` to remove padding, and copy fields out with
  `memcpy()` rather than dereferencing a cast pointer.
- Do write unit tests with Unity under Ceedling and run
  `ceedling test:all`.
- Do mock by header. CMock creates one mock per function prototype in a header, and the test links the
  mock in place of the real function.
- Trap: CMock mocks only header prototypes, and inline functions are excluded by default. Test static
  helpers through the `.c` file or a test-only seam.

Sources: https://docs.zephyrproject.org/4.2.0/kernel/services/interrupts.html ;
https://docs.zephyrproject.org/latest/kernel/services/threads/workqueue.html ;
https://docs.zephyrproject.org/latest/services/pm/system.html ;
https://docs.zephyrproject.org/latest/services/storage/nvs/nvs.html ;
https://docs.zephyrproject.org/4.2.0/services/logging/index.html ;
https://docs.zephyrproject.org/4.2.0/build/dts/howtos.html ;
https://docs.zephyrproject.org/4.2.0/build/kconfig/setting.html ;
https://docs.zephyrproject.org/latest/build/sysbuild/index.html ;
https://gcc.gnu.org/onlinedocs/gcc-10.3.0/gcc/Volatiles.html ;
https://gcc.gnu.org/onlinedocs/gcc-10.3.0/gcc/Optimize-Options.html ;
https://gcc.gnu.org/onlinedocs/gcc-10.3.0/gcc/Code-Gen-Options.html ;
https://gcc.gnu.org/onlinedocs/gcc-10.3.0/gcc/Warning-Options.html ;
https://gcc.gnu.org/onlinedocs/gcc-10.3.0/gcc/Common-Type-Attributes.html ;
https://github.com/ThrowTheSwitch/CMock/blob/master/docs/CMock_Summary.md ;
https://throwtheswitch.org/ceedling
