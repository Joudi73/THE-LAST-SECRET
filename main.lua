-- =========================================================
-- THE LAST SECRET
-- PIXEL ART EDITION
-- Complete main.lua
-- =========================================================

local gameState = "menu"
local currentRoom = "entrance"

local elapsed = 0

-- =========================================================
-- PLAYER
-- =========================================================

local player = {
    x = 400,
    y = 410,
    speed = 180,
    width = 22,
    height = 28
}

local playerDirection = "down"
local playerMoving = false
local playerWalkTime = 0

-- =========================================================
-- OBSTACLES (UNCHANGED)
-- =========================================================

local obstacles = {
    { x = 115, y = 125, w = 115, h = 120 },
    { x = 570, y = 125, w = 115, h = 120 },
    { x = 325, y = 110, w = 150, h = 125 },
    { x = 255, y = 120, w = 48, h = 70 },
    { x = 497, y = 120, w = 48, h = 70 },
    { x = 305, y = 280, w = 190, h = 80 }
}

local libraryObstacles = {
    { x = 95, y = 115, w = 150, h = 255 },
    { x = 555, y = 115, w = 150, h = 255 },
    { x = 305, y = 280, w = 190, h = 85 }
}

local chamberObstacles = {

{ x = 90, y = 115, w = 80, h = 250 },
{ x = 630, y = 115, w = 80, h = 250 },

-- Candle obstacles
{ x = 250, y = 220, w = 60, h = 105 },
{ x = 370, y = 220, w = 60, h = 105 },
{ x = 490, y = 220, w = 60, h = 105 }
}

-- =========================================================
-- INTERACTIONS (UNCHANGED)
-- =========================================================

local nearDesk = false
local nearDoor = false
local nearPortrait = false
local nearBookshelf = false
local nearLibraryDoor = false

local nearMural = false
local nearMoon = false
local nearStar = false
local nearSun = false
local nearChest = false

local message = nil

-- =========================================================
-- EVIDENCE (UNCHANGED)
-- =========================================================

local evidence = {}

local noteCollected = false
local hiddenClueCollected = false
local libraryClueCollected = false

local journalOpen = false
local evidenceDetailOpen = false
local selectedEvidence = nil

local collectingNote = false
local collectingClue = false
local collectingLibraryClue = false

local paintingInspected = false
local searchingPainting = false

local bookshelfInspected = false
local searchingBookshelf = false

-- =========================================================
-- DOORS (UNCHANGED)
-- =========================================================

local codeInputOpen = false
local enteredCode = ""
local currentCode = ""

local libraryDoorUnlocked = false
local libraryPuzzleSolved = false
local secondDoorUnlocked = false

-- Prevent the E key used to open the lock
-- from being entered as part of the code.
local ignoreNextTextInput = false

-- =========================================================
-- THIRD ROOM (UNCHANGED)
-- =========================================================

local muralInspected = false
local candleOrder = {}
local chamberPuzzleSolved = false

-- =========================================================
-- EVIDENCE DESCRIPTIONS
-- =========================================================

local noteText =
    "The house remembers what happened.\n\n"
    .. "Someone left this note on the desk.\n\n"
    .. "But who was here before me?"

local evidenceDescriptions = {
    ["Folded Note"] = noteText,

    ["Hidden Clue"] =
        "Behind the old portrait, you find a small piece of paper.\n\n"
        .. "It contains a strange symbol: III.\n\n"
        .. "Perhaps this symbol is part of the library lock code.",

    ["Silver Bookmark"] =
        "A silver bookmark hidden behind an old book.\n\n"
        .. "The word MOON is engraved on it.\n\n"
        .. "This may be connected to the secret chamber."
}

-- =========================================================
-- COLORS
-- =========================================================

local C = {
    night = { 0.035, 0.035, 0.075 },
    wall = { 0.22, 0.15, 0.14 },
    wallDark = { 0.12, 0.075, 0.075 },
    floor = { 0.25, 0.16, 0.12 },
    floorDark = { 0.14, 0.09, 0.075 },
    wood = { 0.30, 0.16, 0.085 },
    woodLight = { 0.48, 0.28, 0.13 },
    woodDark = { 0.10, 0.055, 0.04 },
    gold = { 0.75, 0.51, 0.24 },
    goldLight = { 1.0, 0.80, 0.48 },
    cream = { 0.91, 0.82, 0.65 },
    carpet = { 0.32, 0.035, 0.065 },
    carpetLight = { 0.52, 0.08, 0.12 },
    blue = { 0.12, 0.18, 0.35 },
    glass = { 0.12, 0.20, 0.38 }
}
-- =========================================================
-- DRAWING HELPERS
-- =========================================================

local function color(c, a)
    love.graphics.setColor(c[1], c[2], c[3], a or 1)
end

local function rect(x, y, w, h, c)
    color(c)
    love.graphics.rectangle("fill", x, y, w, h)
end

local function outline(x, y, w, h, c)
    color(c)
    love.graphics.rectangle("line", x, y, w, h)
end

local function drawLine(x1, y1, x2, y2, c)
    color(c)
    love.graphics.line(x1, y1, x2, y2)
end

local function drawCircle(x, y, r, c, a)
    color(c, a)
    love.graphics.circle("fill", x, y, r)
end

local function drawText(text, x, y, w, size, c, align)
    love.graphics.setFont(love.graphics.newFont(size or 14))
    color(c or C.cream)
    love.graphics.printf(text, x, y, w, align or "center")
end

local function distance(x1, y1, x2, y2)
    return math.sqrt((x1 - x2) ^ 2 + (y1 - y2) ^ 2)
end

-- =========================================================
-- COLLISION (UNCHANGED)
-- =========================================================

local function collides(x, y)
    local px = x - 9
    local py = y + 2
    local pw = 18
    local ph = 12

    local activeObstacles = obstacles

    if currentRoom == "library" then
        activeObstacles = libraryObstacles
    elseif currentRoom == "chamber" then
        activeObstacles = chamberObstacles
    end

    for _, obj in ipairs(activeObstacles) do
        if px < obj.x + obj.w and
            px + pw > obj.x and
            py < obj.y + obj.h and
            py + ph > obj.y then
            return true
        end
    end

    return false
end

-- =========================================================
-- PIXEL ART DECORATION HELPERS
-- =========================================================

local function drawWindow(x, y, w, h)
    rect(x, y, w, h, { 0.075, 0.09, 0.18 })
    rect(x + 6, y + 6, w - 12, h - 12, { 0.16, 0.23, 0.40 })

    -- Moon
    drawCircle(x + w * 0.68, y + h * 0.28, 11, { 0.88, 0.81, 0.67 })

    -- Stars
    for i = 1, 5 do
        local sx = x + 12 + i * 13
        local sy = y + 15 + (i % 3) * 17
        rect(sx, sy, 2, 2, { 0.85, 0.83, 0.75 })
    end

    -- Window frame
    rect(x - 5, y - 5, w + 10, 6, C.woodDark)
    rect(x - 5, y + h - 1, w + 10, 6, C.woodDark)
    rect(x - 5, y, 6, h, C.woodDark)
    rect(x + w - 1, y, 6, h, C.woodDark)

    rect(x + w / 2 - 2, y, 4, h, C.woodLight)
    rect(x, y + h / 2 - 2, w, 4, C.woodLight)

    outline(x - 5, y - 5, w + 10, h + 10, C.gold)
end

local function drawWallLamp(x, y)
    rect(x - 5, y, 10, 17, C.woodDark)
    rect(x - 9, y + 12, 18, 5, C.gold)
    rect(x - 4, y - 8, 8, 13, { 0.95, 0.63, 0.27 })

    drawCircle(
        x, y - 5, 25,
        { 1.0, 0.57, 0.20 },
        0.08 + math.abs(math.sin(elapsed * 3)) * 0.04
    )
end

local function drawCarpet(x, y, w, h)
    rect(x, y, w, h, { 0.13, 0.015, 0.035 })
    rect(x + 7, y + 7, w - 14, h - 14, C.carpet)
    rect(x + 17, y + 17, w - 34, h - 34, C.carpetLight)

    outline(x + 22, y + 22, w - 44, h - 44, C.gold)
    outline(x + 30, y + 30, w - 60, h - 60, { 0.78, 0.48, 0.23 })

    -- Repeated ornamental pattern
    for px = x + 45, x + w - 45, 35 do
        rect(px, y + 23, 3, 8, C.gold)
        rect(px, y + h - 31, 3, 8, C.gold)
        rect(px, y + 23, 12, 2, C.gold)
        rect(px, y + h - 25, 12, 2, C.gold)
    end

    for py = y + 45, y + h - 45, 35 do
        rect(x + 23, py, 8, 3, C.gold)
        rect(x + w - 31, py, 8, 3, C.gold)
    end

    -- Center diamond
    local cx = x + w / 2
    local cy = y + h / 2

    color(C.gold)
    love.graphics.polygon(
        "line",
        cx, cy - 28,
        cx + 28, cy,
        cx, cy + 28,
        cx - 28, cy
    )

    color({ 0.85, 0.55, 0.26 })
    love.graphics.polygon(
        "line",
        cx, cy - 15,
        cx + 15, cy,
        cx, cy + 15,
        cx - 15, cy
    )
end

local function drawDoor(x, y, w, h)
    rect(x - 9, y - 8, w + 18, h + 8, C.woodDark)
    rect(x, y, w, h, { 0.25, 0.12, 0.07 })
    rect(x + 7, y + 7, w - 14, h - 14, C.wood)

    outline(x + 7, y + 7, w - 14, h - 14, C.gold)
    outline(x + 15, y + 15, w - 30, h - 30, { 0.55, 0.34, 0.18 })

    -- Door panels
    outline(x + 19, y + 20, w - 38, h * 0.36, C.gold)
    outline(x + 19, y + h * 0.48, w - 38, h * 0.35, C.gold)

    -- Handle
    drawCircle(x + w - 20, y + h * 0.55, 4, C.goldLight)
end

local function drawPlant(x, y, scale)
    scale = scale or 1

    -- Pot
    rect(x - 12 * scale, y, 24 * scale, 18 * scale, { 0.35, 0.16, 0.10 })
    rect(x - 15 * scale, y - 3 * scale, 30 * scale, 5 * scale, C.woodLight)

    -- Leaves
    rect(x - 2 * scale, y - 25 * scale, 4 * scale, 25 * scale, { 0.12, 0.28, 0.15 })

    color({ 0.15, 0.36, 0.18 })
    love.graphics.polygon(
        "fill",
        x, y - 13 * scale,
        x - 20 * scale, y - 30 * scale,
        x - 5 * scale, y - 31 * scale
    )

    love.graphics.polygon(
        "fill",
        x, y - 16 * scale,
        x + 19 * scale, y - 34 * scale,
        x + 5 * scale, y - 33 * scale
    )

    love.graphics.polygon(
        "fill",
        x, y - 22 * scale,
        x - 5 * scale, y - 43 * scale, x + 5 * scale, y - 39 * scale
    )
end

local function drawBookshelf(x, y, w, h)
    rect(x, y, w, h, C.woodDark)
    rect(x + 6, y + 6, w - 12, h - 12, { 0.23, 0.12, 0.07 })

    outline(x, y, w, h, C.gold)
    outline(x + 5, y + 5, w - 10, h - 10, C.woodLight)

    local bookColors = {
        { 0.45, 0.08, 0.09 },
        { 0.14, 0.25, 0.16 },
        { 0.55, 0.32, 0.12 },
        { 0.13, 0.18, 0.35 },
        { 0.38, 0.13, 0.20 },
        { 0.48, 0.39, 0.20 },
        { 0.22, 0.12, 0.12 }
    }

    local shelfCount = 3
    local shelfHeight = (h - 20) / shelfCount

    for row = 0, shelfCount - 1 do
        local sy = y + 8 + row * shelfHeight

        for col = 0, 5 do
            local bw = 12 + (col % 3) * 3
            local bx = x + 10 + col * 22

            local c = bookColors[((col + row * 2) % #bookColors) + 1]

            rect(bx, sy + 5, bw, shelfHeight - 15, c)
            rect(bx + 2, sy + 9, 2, shelfHeight - 23, C.gold)

            if col % 2 == 0 then
                rect(bx + 3, sy + 15, bw - 6, 2, C.gold)
            end
        end

        rect(x + 5, sy + shelfHeight - 7, w - 10, 7, C.woodLight)
        outline(x + 5, sy + shelfHeight - 7, w - 10, 7, C.gold)
    end

    -- Decorative carved top
    rect(x - 4, y - 9, w + 8, 9, C.woodLight)
    outline(x - 4, y - 9, w + 8, 9, C.gold)
end

local function drawTable(x, y, w, h)
    -- Legs
    rect(x + 12, y + h - 2, 12, 35, C.woodDark)
    rect(x + w - 24, y + h - 2, 12, 35, C.woodDark)

    -- Front panel
    rect(x + 12, y + h - 10, w - 24, 20, { 0.22, 0.10, 0.055 })
    outline(x + 12, y + h - 10, w - 24, 20, C.gold)

    -- Table top
    rect(x, y, w, h, { 0.35, 0.18, 0.09 })
    rect(x + 5, y + 4, w - 10, h - 8, { 0.46, 0.26, 0.13 })
    outline(x, y, w, h, C.gold)

    -- Wood lines
    for i = 1, 4 do
        drawLine(x + 12, y + i * 4, x + w - 12, y + i * 4, { 0.28, 0.13, 0.07 })
    end
end

local function drawCandle(x, y, flameColor)
    rect(x - 5, y, 10, 28, { 0.82, 0.72, 0.53 })
    rect(x - 7, y + 25, 14, 4, C.gold)

    rect(x - 1, y - 4, 2, 5, C.woodDark)

    local flicker = math.sin(elapsed * 8 + x) * 2

    color(flameColor or { 1.0, 0.55, 0.15 })
    love.graphics.polygon(
        "fill",
        x, y - 5,
        x - 5, y - 13 - flicker,
        x, y - 22,
        x + 5, y - 13 + flicker
    )

    drawCircle(
        x, y - 13, 22,
        flameColor or { 1.0, 0.55, 0.15 },
        0.12
    )
end

local function drawStatue(x, y)
    -- Base
    rect(x - 22, y + 38, 44, 12, { 0.24, 0.21, 0.23 })
    outline(x - 22, y + 38, 44, 12, C.gold)

    -- Body
    rect(x - 15, y - 2, 30, 42, { 0.26, 0.25, 0.28 })
    outline(x - 15, y - 2, 30, 42, { 0.48, 0.42, 0.39 })

    -- Head
    rect(x - 11, y - 25, 22, 23, { 0.34, 0.32, 0.34 })
    rect(x - 13, y - 29, 26, 7, { 0.43, 0.38, 0.38 })

    -- Arms
    rect(x - 22, y + 1, 8, 29, { 0.27, 0.25, 0.28 })
    rect(x + 14, y + 1, 8, 29, { 0.27, 0.25, 0.28 })

    -- Details
    rect(x - 5, y - 18, 3, 3, C.gold)
    rect(x + 3, y - 18, 3, 3, C.gold)
end

-- =========================================================
-- LOAD
-- =========================================================

function love.load()
    love.window.setTitle("The Last Secret")
    love.window.setMode(800, 600)

    love.graphics.setDefaultFilter("nearest", "nearest")
    love.graphics.setLineStyle("rough")
end

-- =========================================================
-- UPDATE
-- =========================================================

function love.update(dt)
    elapsed = elapsed + dt

    if gameState ~= "playing" then
        return
    end

    if message or journalOpen or codeInputOpen
        or evidenceDetailOpen then
        playerMoving = false
        return
    end

    local dx, dy = 0, 0

    if love.keyboard.isDown("right", "d") then
        dx = dx + 1
    end

    if love.keyboard.isDown("left", "a") then
        dx = dx - 1
    end

    if love.keyboard.isDown("down", "s") then
        dy = dy + 1
    end

    if love.keyboard.isDown("up", "w") then
        dy = dy - 1
    end

    playerMoving = dx ~= 0 or dy ~= 0

    if playerMoving then
        if math.abs(dx) > math.abs(dy) then
            playerDirection = dx > 0 and "right" or "left"
        else
            playerDirection = dy > 0 and "down" or "up"
        end

        playerWalkTime = playerWalkTime + dt
    else
        playerWalkTime = 0
    end

    if dx ~= 0 and dy ~= 0 then
        dx = dx * 0.7071
        dy = dy * 0.7071
    end

    local newX = player.x + dx * player.speed * dt
    local newY = player.y + dy * player.speed * dt

    newX = math.max(105, math.min(695, newX))

    if not collides(newX, player.y) then
        player.x = newX
    end

    newY = math.max(125, math.min(485, newY))

    if not collides(player.x, newY) then
        player.y = newY
    end

    -- ENTRANCE

    if currentRoom == "entrance" then
        nearDesk =
            distance(player.x, player.y, 400, 320) < 65

        nearDoor =
            distance(player.x, player.y, 400, 490) < 65

        nearPortrait =
            distance(player.x, player.y, 279, 155) < 75
        nearBookshelf = false
        nearLibraryDoor = false

        -- LIBRARY
    elseif currentRoom == "library" then
        nearDesk = false
        nearPortrait = false
        nearDoor = false

        nearBookshelf =
            distance(player.x, player.y, 400, 210) < 100

        nearLibraryDoor =
            distance(player.x, player.y, 400, 490) < 65

        -- SECRET CHAMBER
    elseif currentRoom == "chamber" then
        nearDesk = false
        nearDoor = false
        nearPortrait = false
        nearBookshelf = false
        nearLibraryDoor = false

        nearMural =
            distance(player.x, player.y, 400, 145) < 85

        nearMoon =
            distance(player.x, player.y, 280, 245) < 65

        nearStar =
            distance(player.x, player.y, 400, 245) < 65

        nearSun =
            distance(player.x, player.y, 520, 245) < 65

        nearChest =
            distance(player.x, player.y, 400, 455) < 65
    end
end

-- =========================================================
-- MAIN DRAW
-- =========================================================

function love.draw()
    love.graphics.clear(0.035, 0.035, 0.075)

    if gameState == "menu" then
        drawMenu()
    elseif gameState == "playing" then
        if currentRoom == "entrance" then
            drawRoom()
        elseif currentRoom == "library" then
            drawLibrary()
        elseif currentRoom == "chamber" then
            drawChamber()
        end
    elseif gameState == "escaped" then
        love.graphics.clear(0.04, 0.035, 0.06)

        drawText(
            "THE SECRET DOOR IS OPEN...",
            0, 190, 800, 26, C.goldLight
        )

        drawText(
            "YOU ESCAPED THE OLD LIBRARY",
            0, 270, 800, 20, C.cream
        )

        drawText(
            "THE STORY CONTINUES...",
            0, 410, 800, 18, C.goldLight
        )
    elseif gameState == "completed" then
        drawEnding()
    end
end

-- =========================================================
-- MENU - HAUNTED MANSION
-- =========================================================

function drawMenu()
    love.graphics.clear(0.025, 0.025, 0.07)

    -- Night sky
    rect(0, 0, 800, 600, { 0.035, 0.045, 0.12 })

    -- Moon
    drawCircle(630, 100, 48, { 0.87, 0.82, 0.70 })
    drawCircle(650, 85, 42, { 0.035, 0.045, 0.12 })

    -- Stars
    for i = 1, 35 do
        local x = (i * 73) % 800
        local y = (i * 37) % 250

        rect(x, y, 2, 2, { 0.72, 0.73, 0.86 })
    end

    -- Tree silhouettes
    color({ 0.025, 0.035, 0.065 })
    love.graphics.polygon(
        "fill",
        0, 0, 120, 0, 80, 70, 130, 50,
        60, 120, 95, 115, 25, 200, 0, 210
    )

    drawLine(30, 110, 5, 60, { 0.025, 0.035, 0.065 })
    drawLine(65, 80, 110, 30, { 0.025, 0.035, 0.065 })
    drawLine(50, 145, 100, 125, { 0.025, 0.035, 0.065 })

    -- Mansion body
    rect(155, 230, 490, 370, { 0.075, 0.065, 0.10 })
    rect(180, 255, 440, 345, { 0.12, 0.085, 0.10 })

    -- Mansion roof
    color({ 0.055, 0.05, 0.085 })
    love.graphics.polygon(
        "fill",
        120, 260, 400, 70, 680, 260
    )

    color({ 0.17, 0.14, 0.20 })
    love.graphics.polygon(
        "line",
        120, 260, 400, 70, 680, 260
    )

    -- Roof details
    rect(260, 145, 280, 28, { 0.10, 0.08, 0.12 })
    rect(310, 105, 180, 40, { 0.09, 0.07, 0.11 })

    -- Windows
    drawWindow(220, 290, 80, 100)
    drawWindow(500, 290, 80, 100)
    drawWindow(355, 190, 90, 75)

    -- Warm window lights
    rect(238, 315, 44, 65, { 0.75, 0.36, 0.12 })
    rect(518, 315, 44, 65, { 0.75, 0.36, 0.12 })
    rect(375, 210, 50, 45, { 0.75, 0.36, 0.12 })

    -- Entrance
    rect(330, 430, 140, 170, C.woodDark)
    rect(345, 445, 110, 155, C.wood)
    outline(345, 445, 110, 155, C.gold)

    -- Mansion pillars
    rect(300, 260, 18, 340, { 0.12, 0.09, 0.11 })
    rect(482, 260, 18, 340, { 0.12, 0.09, 0.11 })

    -- Lamps
    drawWallLamp(170, 350)
    drawWallLamp(630, 350)

    -- Steps
    for i = 1, 5 do
        rect(290 - i * 10, 550 + i * 9, 220 + i * 20, 9, { 0.20, 0.18, 0.19 })
        outline(290 - i * 10, 550 + i * 9, 220 + i * 20, 9, { 0.40, 0.34, 0.31 })
    end

    -- Iron fence
    for x = 35, 765, 22 do
        rect(x, 430, 4, 150, { 0.07, 0.075, 0.10 })
        color({ 0.07, 0.075, 0.10 })
        love.graphics.polygon(
            "fill",
            x - 3, 430, x + 2, 414, x + 7, 430
        )
    end

    rect(0, 430, 800, 6, { 0.07, 0.075, 0.10 })
    rect(0, 570, 800, 7, { 0.07, 0.075, 0.10 })

    -- Plants
    drawPlant(95, 520, 1.4)
    drawPlant(705, 520, 1.4)

    -- Title
    drawText("THE", 0, 105, 800, 35, C.goldLight)
    drawText("LAST SECRET", 0, 145, 800, 58, C.goldLight)

    -- Decorative title line
    drawLine(230, 220, 570, 220, C.gold)
    drawCircle(400, 220, 5, C.goldLight)

    -- Start button
    rect(230, 465, 340, 70, { 0.025, 0.025, 0.045 })
    outline(230, 465, 340, 70, C.gold)
    outline(237, 472, 326, 56, { 0.50, 0.32, 0.20 })
    drawText(
        "PRESS ENTER TO START",
        240, 488, 320, 19, C.cream
    )
end

-- =========================================================
-- PLAYER - PIXEL ART
-- =========================================================

local function drawPlayer()
    local x = math.floor(player.x)
    local y = math.floor(player.y)

    local frame = 0

    if playerMoving then
        frame = math.floor(playerWalkTime * 9) % 2
    end

    local legLeft = frame == 1 and 3 or 0
    local legRight = frame == 1 and 0 or 3

    -- Shadow
    drawCircle(x, y + 15, 14, { 0, 0, 0 }, 0.35)

    -- Hair behind head
    rect(x - 9, y - 25, 18, 17, { 0.10, 0.055, 0.035 })

    -- Head
    rect(x - 7, y - 23, 14, 13, { 0.77, 0.54, 0.40 })

    -- Hair
    rect(x - 9, y - 26, 18, 6, { 0.12, 0.065, 0.04 })
    rect(x - 10, y - 21, 4, 10, { 0.12, 0.065, 0.04 })
    rect(x + 6, y - 21, 4, 10, { 0.12, 0.065, 0.04 })

    -- Coat
    rect(x - 10, y - 10, 20, 19, { 0.10, 0.20, 0.31 })
    rect(x - 3, y - 9, 6, 16, { 0.18, 0.31, 0.42 })

    -- Coat details
    rect(x - 1, y - 6, 2, 2, C.gold)
    rect(x - 1, y - 6, 2, 2, C.gold)

    -- Arms
    rect(x - 13, y - 8, 4, 13, { 0.10, 0.18, 0.28 })
    rect(x + 9, y - 8, 4, 13, { 0.10, 0.18, 0.28 })

    -- Hands
    rect(x - 13, y + 4, 4, 3, { 0.77, 0.54, 0.40 })
    rect(x + 9, y + 4, 4, 3, { 0.77, 0.54, 0.40 })

    -- Legs
    rect(x - 7, y + 8 + legLeft, 6, 8 - legLeft, { 0.08, 0.09, 0.13 })
    rect(x + 1, y + 8 + legRight, 6, 8 - legRight, { 0.08, 0.09, 0.13 })

    -- Shoes
    rect(x - 8, y + 14 + legLeft, 8, 3, C.woodDark)
    rect(x, y + 14 + legRight, 8, 3, C.woodDark)

    -- Face direction
    if playerDirection == "down" then
        rect(x - 4, y - 17, 2, 2, { 0.08, 0.045, 0.035 })
        rect(x + 2, y - 17, 2, 2, { 0.08, 0.045, 0.035 })
    elseif playerDirection == "up" then
        rect(x - 9, y - 24, 18, 9, { 0.10, 0.055, 0.035 })
    elseif playerDirection == "left" then
        rect(x - 7, y - 18, 2, 3, { 0.08, 0.045, 0.035 })
    elseif playerDirection == "right" then
        rect(x + 5, y - 18, 2, 3, { 0.08, 0.045, 0.035 })
    end
end

-- =========================================================
-- EVIDENCE BAG
-- =========================================================

local function drawEvidenceBag()
    rect(680, 20, 100, 65, { 0.08, 0.045, 0.035 })
    outline(680, 20, 100, 65, C.gold)

    -- Bag body
    rect(698, 37, 40, 31, { 0.32, 0.17, 0.08 })
    outline(698, 37, 40, 31, C.gold)

    -- Handle
    love.graphics.setLineWidth(4)
    love.graphics.arc(
        "line", "open",
        718, 37, 13, math.pi, math.pi * 2
    )
    love.graphics.setLineWidth(1)

    drawText(tostring(#evidence), 740, 39, 30, 15, C.cream)
    drawText("EVIDENCE", 680, 90, 100, 11, C.cream)
end

-- =========================================================
-- PROMPT
-- =========================================================

local function drawPrompt(text)
    rect(275, 477, 250, 42, { 0.025, 0.02, 0.035 })
    outline(275, 477, 250, 42, C.gold)
    outline(281, 483, 238, 30, { 0.48, 0.30, 0.17 })

    drawText(text, 285, 489, 230, 15, C.cream)
end

-- =========================================================
-- MESSAGE
-- =========================================================

local function drawMessage()
if not message then return end

rect(95, 330, 610, 210, { 0.025, 0.02, 0.035 })
outline(95, 330, 610, 210, C.gold)
outline(102, 337, 596, 196, { 0.42, 0.27, 0.16 })

drawText(message, 120, 355, 560, 15, C.cream)

local instruction = "Press E to close"

if searchingPainting or searchingBookshelf then
    instruction = "Press E to search"
elseif collectingNote or collectingClue
    or collectingLibraryClue then
    instruction = "Press E to collect"
end

drawText(instruction, 120, 510, 560, 12, C.goldLight)
end


-- =========================================================
-- CODE INPUT
-- =========================================================

local function drawCodeInput()
    if not codeInputOpen then return end

    rect(180, 185, 440, 230, { 0.025, 0.02, 0.035 })
    outline(180, 185, 440, 230, C.gold)
    outline(188, 193, 424, 214, { 0.45, 0.29, 0.17 })

    drawText("LIBRARY DOOR LOCK", 200, 215, 400, 22, C.goldLight)
    drawText("ENTER THE SECRET CODE", 200, 270, 400, 15, C.cream)

    rect(300, 310, 200, 48, { 0.79, 0.70, 0.53 })
    outline(300, 310, 200, 48, C.gold)

    drawText(enteredCode .. "_", 310, 322, 180, 20, { 0.12, 0.075, 0.045 })

    drawText("PRESS ENTER TO CONFIRM", 200, 380, 400, 13, C.goldLight)
end

-- =========================================================
-- JOURNAL
-- =========================================================

local function drawJournal()
    rect(145, 110, 510, 380, { 0.025, 0.02, 0.035 })
    outline(145, 110, 510, 380, C.gold)
    outline(153, 118, 494, 364, { 0.45, 0.29, 0.17 })

    drawText("EVIDENCE JOURNAL", 155, 140, 490, 22, C.goldLight)

    if #evidence == 0 then
        drawText("No evidence collected yet.", 180, 260, 440, 15, C.cream)
    else
        for i, item in ipairs(evidence) do
            local itemY = 205 + (i * 43)

            rect(180, itemY - 5, 440, 34, { 0.78, 0.68, 0.49 })
            outline(180, itemY - 5, 440, 34, C.gold)

            drawText(item:upper(), 195, itemY + 3, 410, 14, { 0.14, 0.09, 0.055 }, "left")
        end
    end

    drawText("Press J to close", 155, 455, 490, 12, C.goldLight)
end

-- =========================================================
-- EVIDENCE DETAIL
-- =========================================================

local function drawEvidenceDetail()
    if not evidenceDetailOpen or not selectedEvidence then
        return
    end

    rect(165, 145, 470, 290, { 0.025, 0.02, 0.035 })
    outline(165, 145, 470, 290, C.gold)
    outline(173, 153, 454, 274, { 0.45, 0.29, 0.17 })

    drawText(selectedEvidence:upper(), 185, 180, 430, 20, C.goldLight)

    drawText(
        evidenceDescriptions[selectedEvidence] or "No details available.",
        205, 245, 390, 15, C.cream
    )

    drawText("Press ESC to close", 185, 395, 430, 12, C.goldLight)
end

-- =========================================================
-- COMMON ROOM BACKGROUND
-- =========================================================

local function drawBasicRoom(title, roomType)
    love.graphics.clear(0.035, 0.025, 0.045)

    local wall = { 0.23, 0.16, 0.15 }
    local floor = { 0.23, 0.14, 0.11 }

    if roomType == "library" then
        wall = { 0.17, 0.105, 0.08 }
        floor = { 0.16, 0.09, 0.065 }
    elseif roomType == "chamber" then
        wall = { 0.13, 0.12, 0.18 }
        floor = { 0.12, 0.085, 0.13 }
    end

    -- Back wall
    rect(50, 55, 700, 175, wall)

    -- Wall paneling
    for x = 60, 730, 70 do
        rect(x, 65, 60, 155, { 0.19, 0.12, 0.12 })
        outline(x, 65, 60, 155, { 0.36, 0.24, 0.19 })

        rect(x + 5, 75, 50, 135, { 0.22, 0.14, 0.13 })
        outline(x + 5, 75, 50, 135, { 0.31, 0.20, 0.16 })
    end

    -- Floor
    rect(50, 230, 700, 290, floor)

    -- Floor planks
    for y = 245, 515, 38 do
        drawLine(52, y, 748, y, { 0.09, 0.055, 0.05 })

        for x = 70, 730, 85 do
            drawLine(x, y, x, y + 38, { 0.12, 0.075, 0.06 })
        end
    end

    -- Side wall pillars
    rect(50, 55, 24, 465, { 0.12, 0.075, 0.07 })
    rect(726, 55, 24, 465, { 0.12, 0.075, 0.07 })

    outline(50, 55, 24, 465, C.woodLight)
    outline(726, 55, 24, 465, C.woodLight)

    -- Crown molding
    rect(50, 55, 700, 10, { 0.12, 0.075, 0.07 })
    rect(50, 220, 700, 12, { 0.12, 0.075, 0.07 })

    -- Room title
    drawText(title, 0, 17, 800, 18, C.goldLight)

    -- Controls
    drawText("WASD / ARROW KEYS TO MOVE", 0, 565, 800, 11, C.cream)

    -- Lamps
    drawWallLamp(85, 155)
    drawWallLamp(715, 155)
end

-- =========================================================
-- ENTRANCE HALL
-- =========================================================

function drawRoom()
    drawBasicRoom("THE ENTRANCE HALL", "entrance")

    -- Windows
    drawWindow(115, 110, 115, 120)
    drawWindow(570, 110, 115, 120)

    -- Curtains
    rect(102, 105, 18, 137, { 0.30, 0.035, 0.07 })
    rect(225, 105, 17, 137, { 0.30, 0.035, 0.07 })
    rect(557, 105, 18, 137, { 0.30, 0.035, 0.07 })
    rect(681, 105, 17, 137, { 0.30, 0.035, 0.07 })

    -- Fireplace
    rect(320, 95, 160, 140, { 0.10, 0.06, 0.055 })
    rect(330, 105, 140, 120, { 0.40, 0.24, 0.16 })
    outline(330, 105, 140, 120, C.gold)

    rect(345, 125, 110, 100, { 0.07, 0.035, 0.035 })

    -- Fireplace stones
    for i = 0, 5 do
        rect(332 + i * 24, 110, 19, 9, { 0.52, 0.34, 0.22 })
    end

    -- Fire
    color({ 0.95, 0.25, 0.04 })
    love.graphics.polygon(
        "fill",
        400, 220, 375, 185, 388, 155,
        400, 174, 416, 148, 428, 220
    )

    color({ 1, 0.68, 0.18 })
    love.graphics.polygon(
        "fill",
        400, 220, 390, 190, 405, 170, 415, 220
    )

    drawCircle(400, 190, 40, { 1, 0.42, 0.10 }, 0.12)

    -- Fireplace mantel
    rect(310, 95, 180, 12, C.woodDark)
    rect(315, 91, 170, 5, C.gold)

    -- Portraits
    for _, x in ipairs({ 255, 497 }) do
        rect(x - 5, 105, 58, 83, { 0.10, 0.055, 0.04 })
        rect(x, 110, 48, 73, { 0.45, 0.28, 0.13 })
        rect(x + 5, 115, 38, 63, { 0.10, 0.075, 0.09 })

        drawCircle(x + 24, 132, 10, { 0.52, 0.38, 0.32 })
        rect(x + 12, 143, 24, 32, { 0.19, 0.13, 0.14 })

        rect(x + 5, 115, 38, 3, C.gold)
        outline(x, 110, 48, 73, C.gold)
    end

    -- Armor statue
    drawStatue(105, 180)

    -- Plants
    drawPlant(685, 225, 1.3)

    -- Carpet
    drawCarpet(170, 245, 460, 240)

    -- Table
    drawTable(305, 290, 190, 65)

    -- Papers
    rect(337, 270, 39, 24, { 0.82, 0.75, 0.59 })
    rect(382, 266, 35, 26, { 0.80, 0.72, 0.55 })
    rect(425, 272, 40, 22, { 0.80, 0.72, 0.55 })
    drawLine(342, 278, 369, 278, { 0.38, 0.29, 0.21 })
    drawLine(342, 284, 369, 284, { 0.38, 0.29, 0.21 })

    -- Candles on table
    drawCandle(330, 260)
    drawCandle(470, 260)

    -- Door
    drawDoor(350, 485, 100, 65)

    -- Player
    drawPlayer()

    -- Interactions
    if not message and not journalOpen then
        if nearDesk or nearDoor or nearPortrait then
            drawPrompt("PRESS E TO INSPECT")
        end
    end

    drawMessage()
    drawCodeInput()

    if journalOpen then drawJournal() end

    drawEvidenceDetail()
    drawEvidenceBag()
end

-- =========================================================
-- OLD LIBRARY
-- =========================================================

function drawLibrary()
    drawBasicRoom("THE OLD LIBRARY", "library")

    -- Tall bookshelves
    drawBookshelf(85, 100, 165, 270)
    drawBookshelf(550, 100, 165, 270)

    -- Center upper wall decoration
    rect(295, 90, 210, 95, { 0.12, 0.07, 0.055 })
    outline(295, 90, 210, 95, C.gold)
    outline(303, 98, 194, 79, C.woodLight)

    drawText("THE ARCHIVE", 310, 125, 180, 17, C.goldLight)

    -- -- Small decorative symbols
    -- drawText("III", 305, 153, 45, 12, C.cream)
    -- drawText("MOON", 450, 153, 45, 10, C.cream)

    -- Plants
    drawPlant(80, 390, 1.3)
    drawPlant(720, 390, 1.3)

    -- Carpet
    drawCarpet(235, 220, 330, 270)

    -- Table
    drawTable(305, 305, 190, 65)

    -- Large open book
    rect(350, 270, 48, 27, { 0.78, 0.69, 0.51 })
    rect(402, 270, 48, 27, { 0.78, 0.69, 0.51 })

    rect(355, 274, 38, 18, { 0.90, 0.82, 0.64 })
    rect(407, 274, 38, 18, { 0.90, 0.82, 0.64 })

    drawLine(400, 270, 400, 298, C.woodDark)

    for i = 0, 2 do
        drawLine(360, 280 + i * 5, 390, 280 + i * 5, { 0.43, 0.31, 0.21 })
        drawLine(412, 280 + i * 5, 440, 280 + i * 5, { 0.43, 0.31, 0.21 })
    end

    -- Silver bookmark
    rect(421, 265, 4, 31, { 0.80, 0.83, 0.86 })
    drawCircle(423, 265, 4, C.goldLight)

    -- Table candle
    drawCandle(475, 267)

    -- Side candle stands
    rect(275, 180, 10, 40, C.woodDark)
    drawCandle(280, 160)

    rect(515, 180, 10, 40, C.woodDark)
    drawCandle(520, 160)

    -- Secret door
    drawDoor(350, 485, 100, 65)

    -- Player
    drawPlayer()

    if not message and not journalOpen then
        if nearBookshelf or nearLibraryDoor then
            drawPrompt("PRESS E TO INSPECT")
        end
    end

    drawMessage()
    drawCodeInput()

    if journalOpen then drawJournal() end

    drawEvidenceDetail()
    drawEvidenceBag()
end

-- =========================================================
-- SECRET CHAMBER
-- =========================================================

function drawChamber()
    drawBasicRoom("THE SECRET CHAMBER", "chamber")

    -- Ancient stone wall panels
    for x = 80, 720, 80 do
        rect(x, 90, 65, 300, { 0.16, 0.14, 0.19 })
        outline(x, 90, 65, 300, { 0.42, 0.34, 0.37 })

        outline(x + 7, 100, 51, 280, { 0.29, 0.23, 0.29 })
    end

    -- Ancient banners
    rect(95, 115, 55, 155, { 0.24, 0.035, 0.08 })
    outline(95, 115, 55, 155, C.gold)

    rect(650, 115, 55, 155, { 0.24, 0.035, 0.08 })
    outline(650, 115, 55, 155, C.gold)

    -- Mural frame
    rect(270, 85, 260, 115, { 0.12, 0.09, 0.12 })
    outline(270, 85, 260, 115, C.gold)
    outline(280, 95, 240, 95, { 0.53, 0.39, 0.25 })

    -- Ancient sun/moon symbol
    drawCircle(400, 135, 31, { 0.70, 0.52, 0.29 })
    drawCircle(400, 135, 24, { 0.14, 0.11, 0.17 })

    -- Stars around it
    for i = 1, 8 do
        local angle = i * math.pi / 4
        local sx = 400 + math.cos(angle) * 43
        local sy = 135 + math.sin(angle) * 35
        rect(sx, sy, 4, 4, C.goldLight)
    end

    drawText("THE FINAL TRUTH", 300, 170, 200, 12, C.goldLight)

    -- Side statues
    drawStatue(125, 325)
    drawStatue(675, 325)

    -- Floor carpet
    drawCarpet(185, 350, 430, 165)

    -- Candle platforms
    local candleX = { 280, 400, 520 }

    for i, x in ipairs(candleX) do
        -- Stone pedestal
        rect(x - 30, 265, 60, 60, { 0.25, 0.20, 0.22 })
        outline(x - 30, 265, 60, 60, C.gold)

        rect(x - 23, 272, 46, 45, { 0.16, 0.12, 0.17 })
        outline(x - 23, 272, 46, 45, { 0.46, 0.35, 0.32 })

        -- Symbol on pedestal
        if i == 1 then
            drawText("MOON", x - 28, 295, 56, 10, C.goldLight)
        elseif i == 2 then
            drawText("STAR", x - 28, 295, 56, 10, C.goldLight)
        else
            drawText("SUN", x - 28, 295, 56, 10, C.goldLight)
        end

        -- Candle
        rect(x - 5, 235, 10, 30, { 0.78, 0.69, 0.52 })
        rect(x - 8, 262, 16, 4, C.gold)

        if chamberPuzzleSolved or candleOrder[i] then
            local flameColors = {
                { 0.50, 0.70, 1.0 },
                { 0.75, 0.48, 1.0 },
                { 1.0,  0.52, 0.15 }
            }
            local flame = flameColors[i]
            local flicker = math.sin(elapsed * 8 + i) * 2

            color(flame)
            love.graphics.polygon(
                "fill",
                x, 230,
                x - 7, 218 - flicker,
                x, 205,
                x + 7, 218 + flicker
            )

            drawCircle(x, 218, 30, flame, 0.16)
        end
    end

    -- Chest platform
    rect(320, 480, 160, 15, { 0.20, 0.15, 0.14 })
    outline(320, 480, 160, 15, C.gold)

    -- Chest
    rect(345, 425, 110, 60, { 0.14, 0.065, 0.035 })
    rect(345, 425, 110, 19, { 0.38, 0.19, 0.07 })
    outline(345, 425, 110, 60, C.gold)

    -- Chest panels
    rect(355, 447, 90, 30, { 0.22, 0.10, 0.045 })
    outline(355, 447, 90, 30, { 0.60, 0.39, 0.16 })

    -- Gold bands
    rect(355, 425, 7, 60, C.gold)
    rect(438, 425, 7, 60, C.gold)

    -- Lock
    rect(392, 447, 16, 19, { 0.90, 0.68, 0.25 })
    rect(397, 452, 6, 10, { 0.16, 0.10, 0.05 })

    if chamberPuzzleSolved then
        drawCircle(400, 455, 75, { 1.0, 0.70, 0.25 }, 0.12)
    end

    -- Player
    drawPlayer()

    if not message and not journalOpen then
        if nearMural then
            drawPrompt("PRESS E TO INSPECT")
        elseif nearMoon then
            drawPrompt("PRESS E TO LIGHT MOON")
        elseif nearStar then
            drawPrompt("PRESS E TO LIGHT STAR")
        elseif nearSun then
            drawPrompt("PRESS E TO LIGHT SUN")
        elseif nearChest then
            drawPrompt("PRESS E TO OPEN CHEST")
        end
    end

    drawMessage()

    if journalOpen then drawJournal() end

    drawEvidenceDetail()
    drawEvidenceBag()
end

-- =========================================================
-- ENDING
-- =========================================================

function drawEnding()

love.graphics.clear(0.025, 0.025, 0.07)

-- Moon
drawCircle(735, 525, 38, {0.78, 0.75, 0.68})

-- Mansion silhouette
rect(270, 510, 260, 90, {0.07, 0.06, 0.10})

color({0.07, 0.06, 0.10})
love.graphics.polygon(
    "fill",
    245, 515, 400, 420, 555, 515
)

rect(365, 540, 70, 60, C.woodDark)

-- Main title
drawText("THE LAST SECRET", 0, 65, 800, 38, C.goldLight)

drawText("YOU'VE REACHED THE END...", 0, 135, 800, 20, C.cream)

drawLine(250, 180, 550, 180, C.gold)

-- Story
drawText(
    "Three doors. Three puzzles. One secret waiting to be uncovered.",
    100, 205, 600, 17, C.cream
)

drawText(
    "You thought finding the way out would be the hardest part...",
    100, 250, 600, 17, C.cream
)

drawText(
    "But the truth is, the mansion never wanted to let you leave.",
    100, 295, 600, 17, C.cream
)

drawText(
    "Now, the final secret has been revealed...",
    100, 340, 600, 17, C.cream
)

drawText(
    "The door is finally open.",
    100, 380, 600, 17, C.cream
)

drawLine(250, 420, 550, 420, C.gold)

-- Final message
drawText(
    "You escaped... but was this really the end of the story?",
    50, 440, 700, 20, C.goldLight
)

drawText(
    "THANK YOU FOR PLAYING",
    0, 490, 800, 22, C.goldLight
)
end

-- =========================================================
-- KEYBOARD INPUT
-- =========================================================

function love.keypressed(key)
    -- START
    if gameState == "menu" and key == "return" then
        gameState = "playing"
        currentRoom = "entrance"

        return
    end

    if gameState ~= "playing" then
        return
    end

    -- CODE INPUT
    if codeInputOpen then
        if key == "return" then
            if enteredCode:upper() == currentCode then
                codeInputOpen = false
                enteredCode = ""

                if currentRoom == "entrance" then
                    libraryDoorUnlocked = true
                    libraryPuzzleSolved = true

                    currentRoom = "library"

                    player.x = 400
                    player.y = 420

                    message =
                        "The library door slowly opens...\n\n"
                        .. "You have entered the old library."
                end
            else
                enteredCode = ""
                codeInputOpen = false

                message =
                    "Wrong code!\n\n"
                    .. "Search the room for another clue."
            end
        elseif key == "escape" then
            codeInputOpen = false
            enteredCode = ""
        elseif key == "backspace" then
            enteredCode = enteredCode:sub(
                1, math.max(0, #enteredCode - 1)
            )
        end

        return
    end

    -- EVIDENCE DETAILS
    if evidenceDetailOpen then
        if key == "escape" then
            evidenceDetailOpen = false
            selectedEvidence = nil
        end

        return
    end

    -- MESSAGES
    if message then
        if key == "e" then
            if searchingPainting then
                searchingPainting = false

                message =
                    "You found a hidden piece of paper!\n\n"
                    .. "It contains a strange symbol: III."
                collectingClue = true
                return
            end

            if searchingBookshelf then
                searchingBookshelf = false

                message =
                    "You found an old silver bookmark!\n\n"
                    .. "The word MOON is engraved on it."

                collectingLibraryClue = true
                return
            end

            if collectingNote then
                if not noteCollected then
                    noteCollected = true
                    table.insert(evidence, "Folded Note")
                end

                collectingNote = false
                message = nil
                return
            end

            if collectingClue then
                if not hiddenClueCollected then
                    hiddenClueCollected = true
                    table.insert(evidence, "Hidden Clue")
                end

                collectingClue = false
                message = nil
                return
            end

            if collectingLibraryClue then
                if not libraryClueCollected then
                    libraryClueCollected = true
                    table.insert(evidence, "Silver Bookmark")
                end

                collectingLibraryClue = false
                message = nil
                return
            end

            message = nil
        elseif key == "escape" then
            collectingNote = false
            collectingClue = false
            collectingLibraryClue = false

            searchingPainting = false
            searchingBookshelf = false

            message = nil
        end

        return
    end

    -- JOURNAL
    if key == "j" then
        journalOpen = not journalOpen
        return
    end

    if journalOpen then
        return
    end

    -- ENTRANCE INTERACTIONS

    if currentRoom == "entrance" then
        -- LIBRARY DOOR
        if key == "e" and nearDoor then
            if not libraryDoorUnlocked then
                if hiddenClueCollected then
                    currentCode = "III"
                    codeInputOpen = true
                    enteredCode = ""

                    ignoreNextTextInput = true
                else
                    message =
                        "The library door is locked.\n\n"
                        .. "I need to discover the secret code first."
                end
            end

            return
        end

        -- DESK
        if key == "e" and nearDesk then
            if not noteCollected then
                message = noteText
                collectingNote = true
            else
                message = "I already collected this note."
            end

            return
        end

        -- PORTRAIT
        if key == "e" and nearPortrait then
            if not paintingInspected then
                message =
                    "This old painting looks suspicious.\n\n"
                    .. "Something might be hidden behind it."

                paintingInspected = true
                searchingPainting = true
            elseif not hiddenClueCollected then
                message =
                    "You found a hidden piece of paper!\n\n"
                    .. "It contains a strange symbol: III."

                collectingClue = true
            else
                message =
                "There is nothing else behind this painting."
            end

            return
        end
    end

    -- LIBRARY INTERACTIONS

    if currentRoom == "library" then
        -- BOOKSHELF
        if key == "e" and nearBookshelf then
            if not bookshelfInspected then
                message =
                    "One book is pulled out slightly.\n\n"
                    .. "Something may be hidden behind it."

                bookshelfInspected = true
                searchingBookshelf = true
            elseif not libraryClueCollected then
                message =
                    "You found an old silver bookmark!\n\n"
                    .. "The word MOON is engraved on it."

                collectingLibraryClue = true
            else
                message =
                "You have already searched this bookshelf."
            end

            return
        end

        -- SECRET DOOR TO CHAMBER
        if key == "e" and nearLibraryDoor then
            if libraryClueCollected then
                secondDoorUnlocked = true

                currentRoom = "chamber"

                player.x = 400
                player.y = 420

                message = "The hidden door opens...\n\n"
                    .. "A mysterious chamber lies beyond."
            else
                message =
                    "The door is sealed.\n\n"
                    .. "Something important is missing."
            end

            return
        end
    end

    -- SECRET CHAMBER INTERACTIONS

    if currentRoom == "chamber" then
        -- MURAL
        if key == "e" and nearMural then
            muralInspected = true

            message =
                "An ancient inscription reads:\n\n"
                .. "The night comes first.\n"
                .. "The stars follow.\n"
                .. "The sun rises last.\n\n"
                .. "Light the candles in this order."

            return
        end

        -- CANDLES
        local selectedCandle = nil

        if key == "e" and nearMoon then
            selectedCandle = "moon"
        elseif key == "e" and nearStar then
            selectedCandle = "star"
        elseif key == "e" and nearSun then
            selectedCandle = "sun"
        end

        if selectedCandle then
            if not muralInspected then
                message =
                    "The candles are part of a puzzle.\n\n"
                    .. "I should inspect the wall first."

                return
            end

            if chamberPuzzleSolved then
                message = "All three candles are already burning."
                return
            end

            local expectedOrder = {
                "moon", "star", "sun"
            }

            local nextPosition = #candleOrder + 1

            if selectedCandle == expectedOrder[nextPosition] then
                table.insert(candleOrder, selectedCandle)

                if #candleOrder == 3 then
                    chamberPuzzleSolved = true

                    message =
                        "All three candles are burning!\n\n"
                        .. "A hidden mechanism moves beneath the floor.\n\n"
                        .. "The ancient chest is now unlocked."
                else
                    message =
                        "The candle lights up...\n\n"
                        .. "Something is happening."
                end
            else
                candleOrder = {}

                message =
                    "The flames suddenly disappear!\n\n"
                    .. "Wrong order. Try again."
            end

            return
        end

        -- FINAL CHEST
        if key == "e" and nearChest then
            if chamberPuzzleSolved then
                gameState = "completed"
            else
                message =
                    "The chest is locked.\n\n"
                    .. "I must solve the candle puzzle first."
            end

            return
        end
    end
end

-- =========================================================
-- TEXT INPUT
-- =========================================================

function love.textinput(text)
    if ignoreNextTextInput then
        ignoreNextTextInput = false
        return
    end

    if codeInputOpen and #enteredCode < 6 then
        if text:match("^[%w]$") then
            enteredCode = enteredCode .. text
        end
    end
end

-- =========================================================
-- MOUSE INPUT
-- =========================================================

function love.mousepressed(x, y, button)
    if gameState ~= "playing" or button ~= 1 then
        return
    end

    -- EVIDENCE CLICK
    if journalOpen and not evidenceDetailOpen then
        for i, item in ipairs(evidence) do
            local itemY = 205 + (i * 43)

            if x >= 180 and x <= 620 and
                y >= itemY - 5 and y <= itemY + 29 then
                selectedEvidence = item
                evidenceDetailOpen = true

                return
            end
        end
    end

    -- BAG CLICK
    if not evidenceDetailOpen and
        not message and
        not codeInputOpen and
        x >= 680 and x <= 780 and
        y >= 20 and y <= 85 then
        journalOpen = not journalOpen
    end
end
