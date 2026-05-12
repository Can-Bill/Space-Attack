local scrolling =  0
local imageFond = love.graphics.newImage("images/fond.png")

local vaisseau = {}
local imageVaisseau = love.graphics.newImage("images/ship.png")


local imageEnnemi = love.graphics.newImage("images/ennemi.png")
local ennemis = {}

local timerEnnemis = 0
local frequenceEnnemis = 3

imageTir = love.graphics.newImage("images/tir.png")
local tirs = {}

local imageExplosion = love.graphics.newImage("images/explosion.png")

local score = 0

local scoreFont = love.graphics.newFont("fonts/pixelmix.ttf", 35)
love.graphics.setFont(scoreFont)

sonTir = love.audio.newSource("audios/tir.wav", "static")
sonExplosion = love.audio.newSource("audios/explosion.wav", "static")

local timerExplosion = 0




function InitJeu()
    vaisseau.x = 800 / 2
    vaisseau.y = 600 - imageVaisseau:getHeight()
    vaisseau.explose = false
    ennemis = {}
    tirs = {}
    score = 0
    frequenceEnnemis = 3
    timerExplosion = 0
end

function Tire()
    local leTir = {
        x = vaisseau.x,
        y = vaisseau.y
    }
    table.insert(tirs, leTir)
    sonTir:stop()
    sonTir:play()
end


function Distance(x1, y1, x2, y2)
    local differenceX = x2 - x1
    local differenceY = y2 - y1

    local carreDifferenceX = differenceX ^ 2
    local carreDifferenceY = differenceY ^ 2

    local sommeDesCarres = carreDifferenceX + carreDifferenceY

    local distance = sommeDesCarres ^ 0.5

    return distance
end


--fonction pour recenter le vaisseau suivant l'axe verticale
function DrawCentre(image, x, y)
    love.graphics.draw(image, x, y, 0, 1, 1, imageVaisseau:getWidth() / 2, image:getHeight() / 2)
end


function love.load()
    love.window.setTitle("Space Attack - (C) YawoGameStudio° 2026")
    InitJeu()
end

function love.update(dt)
    scrolling = scrolling + 25 * dt
    if scrolling >= imageFond:getHeight() then
        scrolling = 0
    end

    if love.keyboard.isDown("left") and vaisseau.x > 0 then
        vaisseau.x = vaisseau.x - (200 * dt)

    end

    if love.keyboard.isDown("right") and vaisseau.x - imageVaisseau:getHeight() < 800 then
        vaisseau.x = vaisseau.x + (200 * dt)
    end

    --code pour la partie des ennemis
    timerEnnemis = timerEnnemis + dt

    if timerEnnemis > frequenceEnnemis then
       
        local nouvelEnnemi = {
            x = love.math.random(0, 800),
            y = 0 - imageEnnemi:getHeight(),
        }
        --Ajout de l'ennemi a notre liste de départ
        table.insert(ennemis, nouvelEnnemi)
        
        --reinitialiser le timer
        timerEnnemis = 0
    end


    if frequenceEnnemis > 0.1 then
        frequenceEnnemis = frequenceEnnemis - (0.1 * dt)
    end


    --Mise a jour des ennemis
    for i = #ennemis, 1, -1 do
        local ennemi = ennemis[i]
        ennemi.y = ennemi.y + 200 * dt

        if ennemi.y > 600 + imageEnnemi:getHeight() / 2 then
            table.remove(ennemis, i)
        else
            if Distance(vaisseau.x, vaisseau.y, ennemi.x, ennemi.y) < imageEnnemi:getWidth() then
                vaisseau.explose = true
                sonExplosion:stop()
                sonExplosion:play()
                timerExplosion = 2
                
            end
        end
    end


    --Mise a jour des tirs
    for n = #tirs, 1, -1 do
        local leTir = tirs[n]
        leTir.y = leTir.y - (400 *dt)
        
        if leTir.y < 0 - imageTir:getHeight() / 2 then 
            table.remove(tirs, n)
        else
            --la partie pour les collisions avec les ennemis
            for nc = #ennemis, 1, -1 do
                local lEnnemi = ennemis[nc]
                local tailleEnnemi = imageEnnemi:getWidth()
                if Distance(lEnnemi.x, lEnnemi.y, leTir.x, leTir.y) < tailleEnnemi / 2 then
                    score = score + 1
                    table.remove(ennemis, nc)
                    table.remove(tirs, n)
                    sonExplosion:stop()
                    sonExplosion:play()
                    break 
                end
            end
        end
    end



    if timerExplosion > 0 then
        timerExplosion = timerExplosion - dt
        if timerExplosion <= 0 then
            love.event.quit()
        end
    end

end

function love.draw()

    --Affichage du fond scrollant
    love.graphics.draw(imageFond, 0, scrolling)
    love.graphics.draw(imageFond, 0, scrolling - imageFond:getHeight())

   

    --not vaisseau.explose
    for i, ennemi in ipairs(ennemis) do
        DrawCentre(imageEnnemi, ennemi.x, ennemi.y)
    end

    --Affichage des Tirs
    for k, v in ipairs(tirs) do
        DrawCentre(imageTir, v.x, v.y)
    end

    if vaisseau.explose == false then
         --Affichage du vaisseau
        DrawCentre(imageVaisseau, vaisseau.x, vaisseau.y)
    else
         
        DrawCentre(imageExplosion, vaisseau.x, vaisseau.y)
        love.graphics.printf("GAME OVER", 0, 300, 800, "center")
    end

    --affichage du scoere
    love.graphics.print(score, 5, 5)


end

function love.keypressed(key)

    if key == "space" and #tirs < 3 then
        Tire()
    end
end