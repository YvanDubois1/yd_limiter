yd = {}

yd.minimumspeed = 50    -- vitesse minimum pour activer le limiteur (km/h)
yd.key = 83             -- = (touche pour ON/OFF)

yd.keyup   = 172        -- fleche haut (augmenter)
yd.keydown = 173        -- fleche bas (diminuer)
yd.step    = 5          -- km/h ajoutes / retires a chaque appui
yd.maxspeed = 300       -- vitesse max reglable (km/h)
yd.useMph  = false      -- true = mph au lieu de km/h

yd.tolerance = 3        -- marge (km/h) sous le minimum acceptee a l'activation (50 affiche = 49.x reel)
yd.debug = false         -- true = affiche des infos dans la console F8
