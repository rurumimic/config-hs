# config-hs

## Goal
Design a Haskell configuration system that makes extensions easy while keeping strong static typing.
The project is split into a small core module that loads config + delegates work, and a fruit module
that owns per-fruit configuration and behavior. There are no cyclic dependencies: `Core` imports
`Fruit`, but `Fruit` does not import `Core`.

## Layout

```
app/Main.hs           # CLI entry point
src/Core.hs           # reads config + delegates
src/Fruit.hs          # dispatches by fruit kind
src/Fruit/Types.hs    # shared types (warnings, unknown key policy)
src/Fruit/Apple.hs    # apple-specific config + logic
src/Fruit/Banana.hs   # banana-specific config + logic
src/Fruit/Orange.hs   # orange-specific config + logic
```

## Configuration examples

```yaml
app: MyConfigsApp
version: 1.0.0

fruit:
  kind: apple
  color: red
  sweetness: 7
  options:
    max_price: 5
    season_only: true
```

```yaml
fruit:
  kind: banana
  color: yellow
  curvature: high
  options:
    ripeness: 0.9
```

```yaml
fruit:
  kind: orange
  color: orange
  segments: 12
  options:
    seedless: true
```

```yaml
fruit:
  kind: apple
  color: red
  sweetness: 7
  unknown_field: should_warn
  options:
    max_price: 5
    season_only: true
  unknown_key_policy: warn
```

## Build & run

```
cabal run config-hs -- ./path/to/config.yaml
```

## Extension guide

To add a new fruit, create a new `Fruit.<Name>` module with a `Config` record and a `parseConfig`
function that validates keys. Then add a new constructor and case in `Fruit.parseFruitConfig` and
`Fruit.runFruit`. This keeps `Core` unchanged and avoids cyclic dependencies.
