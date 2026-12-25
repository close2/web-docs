// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the LICENSE_BSD0 file.

import esp32
import esp32.ulp
import gpio

PRESSES ::= ulp.Shared 0
BUTTON ::= gpio.Pin 27 --input --pull-up

main:
  program := ulp.spawn --period=(Duration --ms=20)::
    last := BUTTON.get
    while true:
      now := BUTTON.get
      if last == 1 and now == 0:
        PRESSES.value++
        if PRESSES.value == 10: ulp.wake-main
      last = now
      ulp.yield

  if program.error: print "Error: $program.error"
  print "Number of presses: $PRESSES.value"

  // Give Jaguar some time, so that it can still update the program.
  sleep --ms=10_000

  print "Going to sleep."
  ulp.enable-wakeup
  esp32.deep-sleep (Duration --m=10)
