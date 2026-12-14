---
paths:
  - "**/*.py"
  - "**/pyproject.toml"
  - "**/requirements*.txt"
  - "**/setup.cfg"
  - "**/setup.py"
---
# Python (3.8 to 3.13, per repo pins)

- Read `requires-python`, `python_requires`, or the Dockerfile `FROM python:` line before writing
  syntax; one codebase family can pin 3.8 and another 3.13.
- Don't use `list[int]` or `X | Y` in code that runs on 3.8 or 3.9. `list[int]` needs 3.9 (PEP 585)
  and `X | Y` needs 3.10 (PEP 604). `from __future__ import annotations` only defers annotations,
  so runtime `get_type_hints` or `isinstance` still fails.
- Don't use `match` statements below 3.10 (PEP 634).
- Don't use `asyncio.timeout`, `asyncio.TaskGroup`, or `ExceptionGroup` below 3.11.
- Don't use the `type X = ...` statement or `def f[T]()` generics below 3.12 (PEP 695).
- Don't call `datetime.utcnow()` or `utcfromtimestamp()`; both are deprecated since 3.12. Use
  `datetime.now(timezone.utc)`. Trap: only a DeprecationWarning, so it fails silently.
- Keep datetimes timezone-aware in UTC; use `zoneinfo.ZoneInfo` for named local zones.
- Don't use a mutable default argument (`def f(x=[])`, `={}`); the default is evaluated once. Use
  `None` and build the value inside the function.
- Don't create closures inside a loop that capture the loop variable; bind it with a default
  argument or `functools.partial`. Late binding returns the last value for every closure.
- Use `typing.Protocol` for structural interfaces (3.8+). Use `==` for value equality and `is` only
  for identity checks such as `None` or sentinels (stdtypes.rst:160).
- Chain errors with `raise NewError(...) from err` inside `except`; use `from None` only to hide
  the cause on purpose.
- Don't write bare `except:` or `except Exception: pass`. Catch the named error, or use
  `contextlib.suppress(SpecificError)` (3.4+) when ignoring it is intended.
- Use `logger = logging.getLogger(__name__)` at module top, not the root logger (logging.rst:38).
- Call `logger.exception(...)` inside `except` to keep the traceback; `logger.error` drops it.
- Pass lazy args to logging (`logger.info("x=%s", x)`), not an f-string, so formatting is skipped
  when the level is off.
- Don't call blocking code (`time.sleep`, `requests`, sync boto3, `subprocess.run`) inside
  `async def`; it stalls the whole event loop. Use `await asyncio.to_thread(fn, ...)` (3.9+).
- Keep a strong reference to every task from `create_task`; the loop holds only weak references,
  so an unreferenced task can be collected mid-run. Store it in a set and discard it in a done
  callback.
- Never swallow `asyncio.CancelledError`. It subclasses `BaseException`, so re-raise it instead of
  catching it with `except Exception`.
- Use `asyncio.timeout()` (3.11+) for deadlines, or `asyncio.wait_for()` on 3.8 to 3.10. The
  `wait_for` call cancels the awaitable on timeout.
- Use `TaskGroup` (3.11+) when one failure should cancel sibling work. `gather()` leaves the other
  awaitables running after an error.
- Inside a coroutine, call `asyncio.get_running_loop()`, not `get_event_loop()`; the latter emits
  a DeprecationWarning when no loop is running (3.12).
- Pass an argv list to `subprocess.run` and leave `shell=True` off; with `shell=True`, untrusted
  input becomes shell injection.
- Set `timeout=` and `check=True` on `subprocess.run`; a timeout kills the child and raises
  `TimeoutExpired`, which you must handle.
- Build the Flask app in a factory function, not at import time; keep per-request resources on `g`
  and close them in a `teardown_appcontext` handler.
- Don't pass `request` or `g` to a worker thread; the request context is per thread. Push
  `app.app_context()` in the thread, or pass plain data.
- Never run Flask with `debug=True` or the Werkzeug dev server in production; the debugger allows
  arbitrary code execution.
- Use plain `def` for FastAPI path operations that do blocking I/O (FastAPI runs them in a
  threadpool); `async def` that calls sync I/O blocks the loop.
- Use the `lifespan` argument for startup and shutdown, not `@app.on_event`; `on_event` is
  `@deprecated` in current FastAPI.
- Use the `tmp_path` and `monkeypatch` fixtures; monkeypatch undoes its changes after each test.
- Keep pytest fixtures function-scoped; widen to module or session only for expensive, read-only setup.
- Use `create_autospec` or `patch(..., autospec=True)` so wrong attribute names and call signatures
  fail the test.
- Call mock assertions with parentheses (`m.assert_called_once()`); without them the check is a
  no-op. Ruff rule PGH005 flags it.
- Mark pytest-asyncio tests with `@pytest.mark.asyncio` (default strict mode in 0.24), or set
  `asyncio_mode = "auto"` in config.
- Share one boto3 client across threads, but give each thread its own boto3 resource; resources
  are not thread-safe.
- Use `client.get_paginator(...)` for list and describe calls instead of hand-written NextToken loops.
- Catch `botocore.exceptions.ClientError` and branch on `e.response["Error"]["Code"]`, not on the
  message text.
- Keep paramiko's default `RejectPolicy`, or load known host keys. Never use `AutoAddPolicy` or
  `WarningPolicy` against real hosts.
- Pass `timeout=` to paramiko `SSHClient.connect()`; the default is `None`, which waits forever.
- Use `dbus_next` for asyncio D-Bus services (pinned 0.2.3 in device repos); don't mix in
  dbus-python or pydbus.
- Don't target Python 3.8, 3.9, or 3.10 for new code: all three are past end of life, and AWS
  Lambda has deprecated the 3.8, 3.9, and 3.10 runtimes.

Sources: https://docs.python.org/3.12/library/datetime.html (utcnow deprecated 3.12);
https://docs.python.org/3.12/whatsnew/3.12.html (PEP 695); https://docs.python.org/3.10/whatsnew/3.10.html
(PEP 604, PEP 634); https://docs.python.org/3.9/whatsnew/3.9.html (PEP 585);
https://docs.python.org/3.8/whatsnew/3.8.html (typing.Protocol);
https://docs.python.org/3.12/library/asyncio-task.html (timeout 3.11, to_thread 3.9, task references,
CancelledError, wait_for, gather, TaskGroup); https://docs.python.org/3.12/library/asyncio-eventloop.html;
https://docs.python.org/3.12/library/subprocess.html;
https://docs.python.org/3.12/tutorial/controlflow.html;
https://docs.python.org/3.12/faq/programming.html; https://docs.python.org/3.12/tutorial/errors.html;
https://docs.python.org/3.12/library/stdtypes.html; https://docs.python.org/3.12/library/contextlib.html;
https://docs.python.org/3.12/library/logging.html; https://docs.python.org/3.12/howto/logging.html;
https://devguide.python.org/versions/;
https://docs.aws.amazon.com/lambda/latest/dg/runtime-support-policy.html;
https://flask.palletsprojects.com/en/stable/appcontext/;
https://flask.palletsprojects.com/en/stable/debugging/;
https://flask.palletsprojects.com/en/stable/reqcontext/; https://fastapi.tiangolo.com/async/;
https://github.com/fastapi/fastapi (fastapi/routing.py, on_event); https://docs.pytest.org/en/stable/how-to/
(fixtures, monkeypatch, tmp_path); https://docs.python.org/3.12/library/unittest.mock.html;
https://github.com/pytest-dev/pytest-asyncio; https://github.com/astral-sh/ruff (invalid_mock_access);
https://github.com/boto/boto3 (docs/source/guide: resources, clients, paginators, error-handling);
https://github.com/paramiko/paramiko (paramiko/client.py); https://github.com/altdesktop/python-dbus-next
