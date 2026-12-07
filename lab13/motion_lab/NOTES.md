# Lab 13 Notes

## Part 2

**Curves.easeOutBack (T4):**
Put it on AnimatedAlign. It makes the dot overshoot past the target edge a little bit and then pull back into place, which feels snappier than a plain ease.

**Removing ValueKey from AnimatedSwitcher (T5):**
Without `ValueKey(_count)`, Flutter sees the same `Text` widget type on every rebuild so it just updates the text in place and never runs the fade/scale transition.

**Tapping the FAB twice quickly:**
It turns around smoothly from wherever it currently is instead of jumping or restarting. That shows implicit animations always start from the current animated value, not the original begin value.

**Changing `begin: 0` to `begin: 0.5` in TweenDemo:**
`begin` is only used on the very first build (so on restart it animates from 0.5 to 0). After that, tapping ignores `begin` and animates from the current value to the new `end`.

**Which curve in T6 overshoots and comes back? Is it still a tween between two values?**
`Curves.elasticOut` goes past the end point and oscillates back. Yes, it is still a tween between 0 and 1, the curve just maps `t` to values temporarily above 1 (or below 0) before settling at 1.
