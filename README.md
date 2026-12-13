# BreadCalc – Simple

A no-frills bread calculator for iPhone. Enter your flour weight and baker's percentages; get grams, rough volumes, total dough weight, loaf/pizza portions and total hydration.

- Flour steps in 250 g increments with − / +, or type any amount
- Edit any ingredient by percent, grams, or (tap the pill) by volume
- Add/remove: milk, salt, yeast, baking powder, leaven, poolish, starter, oil, sugar, butter, eggs, honey
- Remembers your last recipe; share it as text
- No accounts, no ads, no tracking, works offline

## Build

Requires Xcode 16+ and [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```sh
xcodegen generate
open BreadCalc.xcodeproj
```

Run tests:

```sh
xcodebuild test -project BreadCalc.xcodeproj -scheme BreadCalc -destination 'platform=iOS Simulator,name=iPhone 17'
```

`project.yml` is the source of truth; the `.xcodeproj` is generated.
