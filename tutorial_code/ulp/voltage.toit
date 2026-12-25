// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the LICENSE_BSD0 file.

import esp32
import esp32.ulp

SENSOR ::= ulp.Adc 34
LEVEL ::= ulp.Shared 0
THRESHOLD ::= 1500

main:
  program := ulp.spawn --period=(Duration --s=1)::
    was-low := false
    while true:
      // The average of 8 measurements.
      sum := 0
      8.repeat: sum += SENSOR.get
      LEVEL.value = sum >> 3
      is-low := LEVEL.value < THRESHOLD
      if is-low and not was-low: ulp.wake-main
      was-low = is-low
      ulp.yield

  if program.error: print "Error: $program.error"
  print "Level: $LEVEL.value"

  // Give Jaguar some time, so that it can still update the program.
  sleep --ms=10_000

  ulp.enable-wakeup
  esp32.deep-sleep (Duration --h=1)
