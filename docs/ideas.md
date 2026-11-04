# Ideas

Things worth keeping that we are not building now. Add the date and a line on why it might matter. Move to `design.md` if adopted.

## 2026-11-04

- *Input buffering for the strike.* Remember a press made late in recovery and fire it as soon as the swing ends. Cheap, and it is a big part of "responsive".
- *Brittle objects the strike can break, and switches it can hit.* Both are in the design doc; the hurtbox already supports them.

- *Walls cast shadows from the lantern.* Add `LightOccluder2D` to walls and turn on `shadow_enabled`. Big mood gain, and it makes "reading" a room with light feel real.
- *Subtle lantern flicker.* A small energy wobble would make the light feel alive. Also a natural hook for the uncanny later ("sometimes the light shows things that aren't there").
- *Bats scatter from the lantern.* Already in the design doc; the light's radius is the thing they would react to.

- *Clock HUD as a sun/moon icon instead of text.* Fits "icons over text" and the 6-year-old pillar.
- *Pocket watch UI to choose a rest time.* Already floated in the design doc; the slice only skips to the next period.
