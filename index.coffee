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
