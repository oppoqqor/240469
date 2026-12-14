# Lab 13 Notes

## Part 1

**First question in Flutter's animation decision tree:**
The top-level tree asks if the animation is more like a drawing (use Rive/Lottie) or code-based, and the code-based implicit vs explicit tree asks whether the animation repeats forever (or needs discontinuous control / multiple widgets coordinated together).

**Which 3 rows in T2 are really explicit (controller-based) under the hood even if you don't create a controller:**
Pre-canned (`OpenContainer` / `FadeThroughTransition`), Shared element (`Hero`), and Animated list (`AnimatedList`). Flutter or the `animations` package creates and drives the `AnimationController` internally for all three.

**Setting `timeDilation = 5.0` and opening a demo:**
The built-in `MaterialPageRoute` page slide/fade transition and the `ListTile` ink splash ripple both became 5x slower too, even though we did not write them.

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

## Part 5

**Asset sources and licences:**
- `assets/lottie/heart.json`: `TwitterHeartButton.json` from `xvrh/lottie-flutter` (`https://github.com/xvrh/lottie-flutter/blob/master/example/assets/TwitterHeartButton.json`), MIT License.
- `assets/rive/vehicles.riv`: `vehicles.riv` from Rive official CDN / `rive-app/rive-flutter` (`https://cdn.rive.app/animations/vehicles.riv`), MIT License.

**Removing `super(repaint: progress)` from `WavePainter`:**
The wave freezes completely. Setting `shouldRepaint` to `true` does not fix it because `shouldRepaint` is only called when the widget rebuilds with a new painter object, and `_CustomDemoState` never calls `setState` on each tick. `super(repaint: progress)` is what tells `RenderCustomPaint` to listen directly to the controller and call `paint` on every frame.

**Lottie JSON `fr`, `ip`, `op` vs `composition.duration`:**
In `assets/lottie/heart.json`, `fr` is `60`, `ip` is `0`, and `op` is `116`. The length is `(116 - 0) / 60 = 1.933` seconds (about `1933 ms`), which matches `composition.duration`.

**What a Rive state machine can do that Lottie cannot:**
A Rive state machine can blend smoothly between different animation states in real time based on live inputs (triggers, booleans, numbers) from app code, whereas a Lottie file is basically a single fixed timeline you can only scrub, play, or reverse.

**When `CustomPainter` is better than a Lottie file:**
When you need tiny bundle size (a few lines of Dart instead of a 30+ KB JSON), dynamic app theme colors at runtime, or shapes driven directly by live data (like a progress ring at any percentage or charts/waveforms).

## Checkpoint questions

**1. Trace one frame of the explicit demo from screen refresh to rotated logo:**
The display vsync signal wakes up the `Ticker` (created by `SingleTickerProviderStateMixin` in `_ExplicitDemoState` inside `lib/demos/explicit_demo.dart`). The `Ticker` calls `AnimationController` (`_controller`, created in `_ExplicitDemoState` in `lib/demos/explicit_demo.dart`), which updates its linear `value` between `0.0` and `1.0` and notifies listeners. `CurvedAnimation` (`_turns`, also created in `_ExplicitDemoState` in `lib/demos/explicit_demo.dart`) reads `_controller.value` and maps it through `Curves.easeInOut`. `RotationTransition` (built in `_ExplicitDemoState.build` in `lib/demos/explicit_demo.dart`) listens to `_turns` and updates its underlying `Transform` / `RenderTransform` render object (created by Flutter's `Transform` widget inside `RotationTransition`), which applies the new rotation matrix and paints the rotated `FlutterLogo` on screen.

**2. Implicit vs explicit (one demo each, why it fits, when to switch):**
- Implicit: `ImplicitDemo` (`lib/demos/implicit_demo.dart`) uses `AnimatedContainer` and `AnimatedOpacity` because we just flip a boolean (`_big`) between two states and do not need manual playback control.
- Explicit: `ExplicitDemo` (`lib/demos/explicit_demo.dart`) uses `AnimationController` because the user needs Forward, Reverse, Repeat, Ping-pong, Stop, and a Slider to scrub the exact frame.
- Switch from implicit to explicit when you need looping (`repeat`), scrubbing, pausing/reversing on demand, physics simulations, or coordinating multiple animations on one timeline.

**3. What a `Tween` decides vs a `Curve`:**
A `Tween` decides the output range of values (begin and end). A `Curve` decides the rate of change over time (remapping linear `t` in `0..1`). For `Tween<double>(begin: 100, end: 200)` at half the duration (`t = 0.5`), `Curves.linear` gives `150`. With `Curves.easeIn`, the value is smaller than `150` (around `131`), because `easeIn` starts slowly and accelerates later.

**4. What `Hero` and `AnimatedList` need, and what breaks if missing:**
- `Hero` needs the exact same `tag` on both routes (and unique tags within a single route). If tags do not match, no flight happens; if two Heroes share a tag on the same screen, Flutter throws a duplicate hero tag exception when navigating.
- `AnimatedList` needs a `GlobalKey<AnimatedListState>` and requires mutating your backing list (`_items`) in lockstep with `insertItem`/`removeItem` at the same index. If they get out of sync or you forget to notify the key, items render wrong or throw a `RangeError`.

**5. Why every `AnimationController` must be disposed and why `vsync` is required:**
- Disposing releases the underlying `Ticker` when the widget leaves the tree. Skipping `dispose()` throws `was disposed with an active Ticker` in debug mode and leaks memory/CPU ticks in release mode.
- `vsync` ties the ticker to the screen refresh rate and mutes it when the route/widget is off-screen. Without `vsync`, animations would waste battery/CPU painting frames that the user cannot even see or run out of sync with display refreshes.
