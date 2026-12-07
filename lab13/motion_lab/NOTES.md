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

## Part 3

**Commenting out `_controller.dispose()` while Repeat is running:**
Going back throws `_ExplicitDemoState was disposed with an active Ticker.` It is caused by the `AnimationController(vsync: this, ...)` created in `_ExplicitDemoState`, because its ticker is still active when `super.dispose()` runs.

**Changing `damping: 12` to `damping: 30` and critical damping:**
At `damping: 12`, the card overshoots the center and wobbles a few times before stopping. At `damping: 30`, it slides straight back to center with no bounce at all. Critical damping is `2 * sqrt(180 * 1)` which is about `26.83`, so `26.83` (or higher) gives no overshoot.

**Which parts of the staggered animation overlapped:**
In the sample, width (`0.25..0.6`) and radius (`0.5..0.8`) ran together between `0.5` and `0.6`, and radius (`0.5..0.8`) and color (`0.75..1.0`) also overlapped between `0.75` and `0.8`. Changing them to `0.0..0.25`, `0.25..0.5`, `0.5..0.75`, and `0.75..1.0` makes each step wait for the previous one to finish.

**Why `AnimatedBuilder` instead of `setState` in `addListener`:**
Calling `setState` inside `addListener` rebuilds the entire screen (`Scaffold`, `AppBar`, buttons, etc.) on every frame. `AnimatedBuilder` listens to the controller itself and only rebuilds the small widget returned by its `builder`.

## Part 4

**Two Heroes on the same screen with the same tag:**
Nothing crashes when the screen first loads, but as soon as you tap to navigate (when the Hero flight starts), Flutter throws `There are multiple heroes that share the same tag within a subtree.`

**Why `removeItem` needs a builder for the removed item:**
Because we already deleted the item from `_items` before calling `removeItem`, so `itemBuilder` cannot read it from the list anymore. The row still has to be drawn while it fades and shrinks out, so `removeItem` takes a one-off builder using the saved `removed` value.

**`FadeThroughTransition` vs `SharedAxisTransition`:**
`SharedAxisTransition` tells the user two screens sit next to each other in space (sliding along X, Y, or Z), so it fits multi-step onboarding or wizard flows with Back and Next. `FadeThroughTransition` is for unrelated destinations that do not have a spatial link, like switching bottom navigation tabs (Inbox vs Starred).

**Trying `AnimatedGrid` in 2 columns (T14):**
Changing `AnimatedList` to `AnimatedGrid` swaps `GlobalKey<AnimatedListState>` for `GlobalKey<AnimatedGridState>` and adds a `gridDelegate` (`SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2)`). Also, `ScaleTransition` + `FadeTransition` looks better than `SizeTransition` in a grid because each cell has a fixed box size.
