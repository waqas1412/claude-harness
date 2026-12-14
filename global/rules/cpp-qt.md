---
paths:
  - "**/*.cpp"
  - "**/*.hpp"
  - "**/*.cc"
  - "**/*.hh"
  - "**/*.cxx"
  - "**/*.qml"
  - "**/*.pro"
  - "**/*.pri"
  - "**/CMakeLists.txt"
---
# C++17, Qt 5.15 (QML, QtDBus), CMake 3.10+ (C++17 ISO; Qt 5.15 LTS; CMake 3.10 minimum)

- Don't write `new` or `delete` in application code; use `std::make_unique` or `std::make_shared` (CG R.11).
- Use `std::unique_ptr` for single ownership; use `std::shared_ptr` only when ownership is truly shared (CG R.20, R.21).
- Never hand ownership over through a raw `T*` or `T&`; a raw pointer is non-owning (CG I.11, R.3).
- Follow the rule of zero; if you define or `=delete` any of copy, move, or destructor, define or delete all of them (CG C.20, C.21).
- Hold every resource in an RAII object; lock with a guard, never a bare `lock()`/`unlock()` pair (CG R.1, E.6, CP.20).
- Make a base-class destructor public and virtual, or protected and non-virtual (CG C.35).
- Mark single-argument constructors `explicit` by default (CG C.46).
- Make move operations `noexcept` (CG C.66), and declare any function that must not throw `noexcept` (CG F.6).
- Declare objects `const` or `constexpr` unless you must change them later (CG ES.25).
- Use `enum class`, not a plain `enum` (CG Enum.3).
- Write `nullptr`, never `0` or `NULL` (CG ES.47).
- Avoid casts, and never cast away `const` (CG ES.48, ES.50).
- Throw an exception to signal that a function cannot do its job (CG E.2); keep the project's exception setting consistent.
- Give each `QObject` a parent or own it with a smart pointer; a parent deletes its children when it is destroyed (Qt 5.15 QObject).
- Don't delete a child that you already gave to a parent, and don't copy `QObject` subclasses; pass pointers (Qt 5.15 QObject).
- Use `deleteLater()` to delete from inside a slot or signal; deletion waits for the event loop and never happens after
  the loop has stopped (Qt 5.15 QObject::deleteLater).
- Hold a non-owned `QObject` pointer in a `QPointer`; it turns null when the object is destroyed (Qt 5.15 QPointer).
- Trap: `moveToThread()` fails on an object that has a parent; move the worker object before it gets a parent, or
  create it without one (Qt 5.15 Threads and QObjects).
- Never touch widgets or other GUI classes from a worker thread; they are only usable on the main thread (Qt 5.15
  Threads and QObjects).
- Rely on the default AutoConnection for cross-thread signals: same thread calls directly, other threads queue
  (Qt 5.15 Threads and QObjects).
- Connect with function pointers, `connect(sender, &Sender::sig, receiver, &Receiver::slot)`, so the compiler checks
  signatures; avoid the `SIGNAL()`/`SLOT()` macros (Qt 5.15 Signals and Slots).
- Pass a context object when connecting a lambda; the connection is dropped when that context is destroyed, so keep
  captured objects alive (Qt 5.15 Signals and Slots).
- Give every `Q_PROPERTY` that QML binds to a `NOTIFY` signal, or bindings will not update (Qt 5.15 The Property System).
- Emit a property's `NOTIFY` only when the value really changed, so bindings are not re-run for nothing (Qt 5.15
  The Property System).
- Trap: assigning a static value to a QML property from JavaScript removes its binding for good; use `qt.qml.binding.removal`
  logging to find these (Qt 5.15 Property Binding).
- Set QML context properties during startup only; changing a context re-evaluates every binding in it (Qt 5.15 C++
  to QML context properties).
- Don't call blocking `QDBusInterface::call()` from GUI code; it re-enters the event loop while it waits. Use
  `asyncCall()` with a `QDBusPendingCallWatcher` and handle `finished()` (Qt 5.15 QDBusAbstractInterface,
  QDBusPendingCallWatcher).
- Trap: `QDBusPendingCall::waitForFinished()` suspends the calling thread until the reply arrives (Qt 5.15
  QDBusPendingCallWatcher).
- Trap: Qt 6 may remove APIs deprecated in 5.15, for example `QTextStream::setCodec()` (use `setEncoding()`); do
  not add new uses of 5.15-deprecated APIs (Qt 6 porting guide).
- Use `target_include_directories`, `target_compile_definitions`, and `target_link_libraries` on a target; avoid
  global `include_directories()` in new code because it leaks into every target in the directory (CMake
  include_directories).
- Use `PRIVATE` for a link that is internal, `PUBLIC` when the headers expose it, and `INTERFACE` for header-only
  use (CMake target_link_libraries).
- Pass the cross toolchain with `-DCMAKE_TOOLCHAIN_FILE`; set `CMAKE_SYSTEM_NAME` and `CMAKE_SYSTEM_PROCESSOR`
  there, and set `CMAKE_FIND_ROOT_PATH_MODE_*` so the host's libraries are not picked up (CMake cmake-toolchains).
- Build a memory-error run with `-fsanitize=address` and `-fno-omit-frame-pointer` for readable stacks; expect about
  2x slowdown (Clang AddressSanitizer).

Sources: https://isocpp.github.io/CppCoreGuidelines/CppCoreGuidelines ;
https://doc.qt.io/qt-5/qobject.html ; https://doc.qt.io/qt-5/threads-qobject.html ;
https://doc.qt.io/qt-5/signalsandslots.html ; https://doc.qt.io/qt-5/properties.html ;
https://doc.qt.io/qt-5/qtqml-syntax-propertybinding.html ; https://doc.qt.io/qt-5/qtqml-cppintegration-contextproperties.html ;
https://doc.qt.io/qt-5/qdbusabstractinterface.html ; https://doc.qt.io/qt-5/qdbuspendingcallwatcher.html ;
https://doc.qt.io/qt-5/qpointer.html ; https://doc.qt.io/qt-6/portingguide.html ;
https://cmake.org/cmake/help/latest/command/target_link_libraries.html ;
https://cmake.org/cmake/help/latest/command/include_directories.html ;
https://cmake.org/cmake/help/latest/manual/cmake-toolchains.7.html ;
https://clang.llvm.org/docs/AddressSanitizer.html
