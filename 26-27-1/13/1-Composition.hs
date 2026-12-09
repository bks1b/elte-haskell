module Composition where

-- Mi a közös ezekben a függvényekben?
filterEvens :: Integral a => [a] -> [a]
filterEvens xs = filter even xs
--              (filter even) xs

safeTail :: [a] -> [a]
safeTail xs = drop 1 xs
--           (drop 1) xs

{-
Zavarhatja a szemünket, hogy az egyenlőség mindkét oldalának csak a végén szerepel a paraméter

Általában törekszünk a pointfree stílusra:
    A paraméter csak másodlagos adat
    A hangsúly a függvényeken, és a rajtuk végzett műveleteken van

A curryzés miatt ekvivalens, ha elhagyjuk ezt a paramétert mindkét oldalról
    Kijelentjük, hogy a két parciálisan alkalmazott függvény minden paraméterre egyenlő
-}
filterEvens' :: Integral a => [a] -> [a]
filterEvens' = filter even

safeTail' :: [a] -> [a]
safeTail' = drop 1

{-
Eta-redukció: mindkét oldalról elhagyjuk az utolsó paramétert
    (ha az nem szerepel a kifejezésben más helyen)

add :: Num a => a -> a -> a
add x y = (+) x y
     ||
     \/
add x = (+) x
     ||
     \/
add = (+)

productFrom :: Num a => a -> [a] -> a
productFrom acc xs = foldl' (*) acc xs
               ||
               \/
productFrom acc = foldl' (*) acc
               ||
               \/
productFrom = foldl' (*)
-}

-- Ezzel mit kezdhetünk?
square :: Num a => a -> a
square x = (*) x x

-- Ezzel mit kezdhetünk?
abs' :: Integral a => a -> a
abs' x | x >= 0 = x
abs' x = negate x

-- Mi a helyzet két függvény kompozíciójával?
notNull :: [a] -> Bool
notNull xs = not (null xs)

{-
Ideje, hogy bevezessük a kompozíció függvényt: célja a fenti kifejezés egyszerűsítése
    (f . g) visszaad egy függvényt,
    ami először g-t alkalmazza a paraméterre,
    majd f-et alkalmazza erre az eredményre

                                  (.) :: (b -> c) -> (a -> b) -> (a -> c)
> (f . g) x = f (g x)                 /\ 
              |  | \-- x :: a      \  ||
              |  \---- g :: a -> b |==//
              \------- f :: b -> c /

(ez teljesen megfelel a matematikából ismert definíciónak)

Függvényközpontú definíció: (miért ekvivalens?)
> f . g = \x -> f (g x)

"notNull" esetén mi lesz "f" és "g"?
-}
notNull' :: [a] -> Bool
notNull' xs = (not . null) xs

-- már eta-redukálhatunk, így elértük a legszebb alakot:
notNull'' :: [a] -> Bool
notNull'' = not . null

-- Mi a helyzet több függvény esetén?
intSqrt :: Integral a => a -> String
intSqrt x = show (floor (sqrt (fromIntegral x)))

{-
> :i (.)
infixr 9 .

(.) jobb-asszociatív, tehát jobbról balra haladva behelyettesítjük, és elhagyjuk a zárójeleket
    A függvények láncszerűen, jobbról balra adják át a részeredményt
-}
intSqrt' :: Integral a => a -> String
intSqrt' x = (show . floor . sqrt . fromIntegral) x

-- legszebb alakban:
intSqrt'' :: Integral a => a -> String
intSqrt'' = show . floor . sqrt . fromIntegral

{-
Ezt megjegyezhetjük egy egyszerű "átírási szabályként", pl.:
> \t -> f x (g y (h z t))
          ||
          \/
> \t -> f x $ g y $ h z t
          ||
          \/
> \t -> (f x . g y . h z) t
          ||
          \/
> f x . g y . h z
(a kötési erősség miatt nem kell a pontok között zárójeleznünk)
-}

-- Ezzel mit kezdhetünk?
dotProduct :: Num a => [a] -> [a] -> a
dotProduct v w = sum (zipWith (*) v w)

-- Ezzel mit kezdhetünk?
mapMap :: (a -> b) -> [[a]] -> [[b]]
mapMap f xss = map (\xs -> map f xs) xss

{-
Itt mi mindent tudunk egyszerűsíteni?
    (érdekesség: https://pointfree.io)
-}
map' :: (a -> b) -> [a] -> [b]
map' f xs = foldr (\x a -> f x : a) [] xs

-- Mit csinálhat a függvény? (Legendre-képlet)
factZeroes :: Int -> Int
factZeroes = sum . drop 1 . takeWhile (/= 0) . iterate (`div` 5)
