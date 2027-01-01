class CoffeeScriptGameEngine
    constructor: (width, height) ->
        @canvas = document.getElementById('gameCanvas')
        @ctx = @canvas.getContext('2d')
        @canvas.width = width or 800
        @canvas.height = height or 600
        @running = false
        @lastTime = 0
        @keysDown = {}
        @isTouching = false
        @touchPosition = null
        @_bindInput()

    # Screen properties
    screenWidth: -> @canvas.width
    screenHeight: -> @canvas.height

    # Game lifecycle methods to be overridden by the user
    initialize: ->
    update: (dt) -> _ = dt
    draw: (ctx) -> _ = ctx

    start: ->
        return if @running
        @running = true
        @initialize()
        @lastTime = performance.now()
        requestAnimationFrame @gameLoop

    stop: ->
        @running = false

    gameLoop: (timestamp) =>
        return unless @running
        deltaTime = (timestamp - @lastTime) / 1000
        @lastTime = timestamp
        @update(deltaTime)
        @draw(@ctx)
        requestAnimationFrame @gameLoop

    _bindInput: ->
        document.addEventListener 'keydown', (e) =>
            @keysDown[e.key] = true
        document.addEventListener 'keyup', (e) =>
            @keysDown[e.key] = false
        @canvas.addEventListener 'touchstart', (e) =>
            e.preventDefault()
            @_updateTouch(e)
            @isTouching = true
        @canvas.addEventListener 'touchend', (e) =>
            e.preventDefault()
            @isTouching = false
        @canvas.addEventListener 'touchmove', (e) =>
            e.preventDefault()
            @_updateTouch(e)

    _updateTouch: (e) ->
        touch = e.touches[0]
        return unless touch
        rect = @canvas.getBoundingClientRect()
        @touchPosition = new Vector2(touch.clientX - rect.left, touch.clientY - rect.top)

    isKeyDown: (key) ->
        @keysDown[key] is true

    isMovingLeft: ->
        @isKeyDown('ArrowLeft') or @isKeyDown('a') or @isKeyDown('A')

    isMovingRight: ->
        @isKeyDown('ArrowRight') or @isKeyDown('d') or @isKeyDown('D')

    isMovingUp: ->
        @isKeyDown('ArrowUp') or @isKeyDown('w') or @isKeyDown('W')

    isMovingDown: ->
        @isKeyDown('ArrowDown') or @isKeyDown('s') or @isKeyDown('S')

    isTouchActive: ->
        @isTouching

    getTouchPosition: ->
        @touchPosition

    clearScreen: (color = 'black') ->
        @ctx.fillStyle = color
        @ctx.fillRect(0, 0, @canvas.width, @canvas.height)

class Vector2
    constructor: (@x, @y) ->

    add: (other) ->
        new Vector2(@x + other.x, @y + other.y)

    subtract: (other) ->
        new Vector2(@x - other.x, @y - other.y)

    scale: (scalar) ->
        new Vector2(@x * scalar, @y * scalar)

    magnitude: ->
        Math.sqrt(@x * @x + @y * @y)

    normalize: ->
        mag = @magnitude()
        return new Vector2(0, 0) if mag is 0
        new Vector2(@x / mag, @y / mag)

    dot: (other) ->
        @x * other.x + @y * other.y

    distance: (other) ->
        dx = @x - other.x
        dy = @y - other.y
        Math.sqrt(dx * dx + dy * dy)

class Rectangle
    constructor: (@x, @y, @width, @height) ->

    contains: (point) ->
        point.x >= @x and point.x <= @x + @width and
        point.y >= @y and point.y <= @y + @height

    intersects: (other) ->
        @x < other.x + other.width and @x + @width > other.x and
        @y < other.y + other.height and @y + @height > other.y

    center: ->
        new Vector2(@x + @width / 2, @y + @height / 2)

class Sprite
    constructor: (@image, @x = 0, @y = 0, @width = null, @height = null) ->

    draw: (ctx) ->
        w = @width or @image.width
        h = @height or @image.height
        ctx.drawImage(@image, @x, @y, w, h)

class SpriteSheet
    constructor: (@image, @frameWidth, @frameHeight) ->
        @columns = Math.floor(@image.width / @frameWidth)
        @rows = Math.floor(@image.height / @frameHeight)

    getFrame: (index) ->
        col = index % @columns
        row = Math.floor(index / @columns)
        return
            x: col * @frameWidth
            y: row * @frameHeight
            width: @frameWidth
            height: @frameHeight

class Animation
    constructor: (@spriteSheet, @frameIndices, @frameDuration = 0.1) ->
        @currentIndex = 0
        @timer = 0
        @playing = true

    update: (dt) ->
        return unless @playing
        @timer += dt
        if @timer >= @frameDuration
            @timer = 0
            @currentIndex = (@currentIndex + 1) % @frameIndices.length

    getCurrentFrame: ->
        index = @frameIndices[@currentIndex]
        @spriteSheet.getFrame(index)

    draw: (ctx, x, y, width, height) ->
        frame = @getCurrentFrame()
        w = width or frame.width
        h = height or frame.height
        ctx.drawImage(
            @spriteSheet.image,
            frame.x, frame.y, frame.width, frame.height,
            x, y, w, h
        )

class AudioPlayer
    constructor: ->
        @clips = {}

    load: (name, url) ->
        @clips[name] = new Audio(url)

    play: (name) ->
        clip = @clips[name]
        if clip
            clip.currentTime = 0
            clip.play()

    setVolume: (name, volume) ->
        clip = @clips[name]
        clip.volume = volume if clip

class Font
    constructor: (@family = 'Arial', @size = 16, @color = '#000000') ->

    draw: (ctx, text, x, y) ->
        ctx.fillStyle = @color
        ctx.font = "#{@size}px #{@family}"
        ctx.textBaseline = 'top'
        ctx.fillText(text, x, y)

    measure: (ctx, text) ->
        ctx.font = "#{@size}px #{@family}"
        ctx.measureText(text).width

if typeof module isnt 'undefined' and module.exports?
    module.exports =
        CoffeeScriptGameEngine: CoffeeScriptGameEngine
        Vector2: Vector2
        Rectangle: Rectangle
        Sprite: Sprite
        SpriteSheet: SpriteSheet
        Animation: Animation
        AudioPlayer: AudioPlayer
        Font: Font
else
    window.CoffeeScriptGameEngine = CoffeeScriptGameEngine
    window.Vector2 = Vector2
    window.Rectangle = Rectangle
    window.Sprite = Sprite
    window.SpriteSheet = SpriteSheet
    window.Animation = Animation
    window.AudioPlayer = AudioPlayer
    window.Font = Font