# CoffeeScript Game Engine (HTML5)

## Description

A super simple, minimal game engine written in CoffeeScript for HTML5 canvas.

This game engine is primarily designed for **educational purposes**, or **hobby projects** with minimal setup and maintenance.

```bash
git clone https://github.com/Pac-Dessert1436/CoffeeScriptGameEngine.git
cd CoffeeScriptGameEngine
npm install
```

## Prerequisites

- [Node.js](https://nodejs.org/) (for the CoffeeScript compiler)
- A modern web browser with canvas support

## Example Usage

Subclass `CoffeeScriptGameEngine` and override the three lifecycle phases (`initialize`, `update`, and `draw`) to create your own game. _Game title can be set using the `document.title` setter._

```coffee
Engine = window.CoffeeScriptGameEngine
Font = window.Font

class MyGame extends Engine
    constructor: ->
        super(800, 600)
        document.title = 'My Game'

    initialize: ->
        @player =
            x: @screenWidth() / 2
            y: @screenHeight() / 2
            speed: 200
        @label = new Font('Arial', 20, '#ffffff')

    update: (deltaTime) ->
        if @isMovingLeft()
            @player.x -= @player.speed * deltaTime
        if @isMovingRight()
            @player.x += @player.speed * deltaTime
        if @isMovingUp()
            @player.y -= @player.speed * deltaTime
        if @isMovingDown()
            @player.y += @player.speed * deltaTime
        if @isTouchActive()
            pos = @getTouchPosition()
            @player.x = pos.x
            @player.y = pos.y

    draw: (ctx) ->
        @clearScreen('#1a1a2e')
        ctx.fillStyle = '#e94560'
        ctx.beginPath()
        ctx.arc(@player.x, @player.y, 15, 0, Math.PI * 2)
        ctx.fill()
        @label.draw(ctx, 'Arrow keys / WASD / touch to move', 16, 16)

(new MyGame()).start()
```

## API Reference

### `CoffeeScriptGameEngine`

| Method | Description |
| --- | --- |
| `constructor(width, height)` | Sets up the `#gameCanvas` element and input listeners. |
| `screenWidth()` | Returns the current canvas width. |
| `screenHeight()` | Returns the current canvas height. |
| `initialize()` | Override — runs once when `start()` is called. |
| `update(deltaTime)` | Override — runs every frame. `deltaTime` is in seconds. |
| `draw(context)` | Override — runs every frame after `update`. |
| `start()` | Starts the game loop. Safe to call once. |
| `stop()` | Halts the game loop. |
| `clearScreen(color)` | Fills the canvas with the given color. |
| `isKeyDown(key)` | Whether a specific key is currently held. |
| `isTouchActive()` | Whether the screen is currently being touched. |
| `getTouchPosition()` | `Vector2` of the last touch point (canvas-relative). |

> **Bonus:** `isMovingLeft()`, `isMovingRight()`, `isMovingUp()`, and `isMovingDown()` are helper methods for arrow keys or WASD keys.

### Supporting classes

| Class | Purpose |
| --- | --- |
| `Vector2` | 2D vector math (`add`, `subtract`, `scale`, `magnitude`, `normalize`, `dot`, `distance`). |
| `Rectangle` | AABB helpers (`contains`, `intersects`, `center`). |
| `Sprite` | A single drawable image at an optional position and size. |
| `SpriteSheet` | Atlas that maps a flat frame index to a source rectangle. |
| `Animation` | Time-based frame playback driven by a `SpriteSheet`. |
| `AudioPlayer` | Loads and plays clips by name with per-clip volume. |
| `Font` | Styled text rendering with `draw(context, text, x, y)` and `measure`. |

## Compile & Run

Compile the CoffeeScript sources to JavaScript:

```bash
node_modules\.bin\coffee -c CoffeeScriptGameEngine.coffee index.coffee

# alternatively:
npx coffee -c CoffeeScriptGameEngine.coffee index.coffee
```

Then open `index.html` in a browser. Alternatively, serve the folder with any static server:

```bash
npx serve .
```

## License

BSD 3-Clause License. See [LICENSE](LICENSE) file for details.
