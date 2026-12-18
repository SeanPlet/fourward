"""Real and simulated clocks. Mock tests never sleep for real."""
from __future__ import annotations

import datetime as dt
import time
from typing import Callable

from .util import utcnow


class RealClock:
    simulated = False

    def now(self) -> dt.datetime:
        return utcnow()

    def monotonic(self) -> float:
        return time.monotonic()

    def sleep(self, seconds: float) -> None:
        if seconds > 0:
            time.sleep(seconds)


class SimClock:
    """Deterministic clock. sleep() advances time instantly and fires scheduled callbacks."""

    simulated = True

    def __init__(self, start: dt.datetime):
        self._t = start
        self._mono = 0.0
        self.sleeps: list[float] = []
        self._events: list[tuple[dt.datetime, Callable[[], None]]] = []
        self.real_sleep_calls = 0

    def now(self) -> dt.datetime:
        return self._t

    def monotonic(self) -> float:
        return self._mono

    def at(self, when: dt.datetime, fn: Callable[[], None]) -> None:
        self._events.append((when, fn))
        self._events.sort(key=lambda e: e[0])

    def after(self, seconds: float, fn: Callable[[], None]) -> None:
        self.at(self._t + dt.timedelta(seconds=seconds), fn)

    def sleep(self, seconds: float) -> None:
        seconds = max(0.0, float(seconds))
        self.sleeps.append(seconds)
        target = self._t + dt.timedelta(seconds=seconds)
        while self._events and self._events[0][0] <= target:
            when, fn = self._events.pop(0)
            if when > self._t:
                self._mono += (when - self._t).total_seconds()
                self._t = when
            fn()
        if target > self._t:
            self._mono += (target - self._t).total_seconds()
            self._t = target

    advance = sleep
